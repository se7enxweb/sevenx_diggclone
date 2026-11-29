<?php
/**
 * digg.one's REST actions for members' own agents (routes: sevenxDiggRestProvider). Every action runs as the
 * signed-in REST user (a personal API key's member) and applies the same rules as the web pages:
 *  - stories and categories: what the member may read;
 *  - submit: content/create of the story class in the chosen category (the web submit's policy), published through
 *    the publish operation, so the same workflows (moderation) run;
 *  - digg and undigg: the web vote itself, sevenx_digg's contextual/collectdigginformation view, run with the same
 *    form values the story page posts (one vote per member and story; undigg sets it to "undigg"; the story's view
 *    caches are expired there, as on the web).
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 */
class sevenxDiggRestController extends ezpRestMvcController
{
    /** Node of "c", the parent of every category */
    const CATEGORY_ROOT = 687;
    /** The classes that are listed as stories */
    const STORY_CLASSES = 'story,image,youtube_video,instagram_video';

    public function doCategories()
    {
        $root = eZContentObjectTreeNode::fetch( self::CATEGORY_ROOT );
        if ( !$root || !$root->canRead() )
            return self::status( 404, array( 'error' => 'not_found' ) );
        $out = array();
        $classID = (int)eZContentClass::classIDByIdentifier( 'story' );
        foreach ( $root->subTree( array( 'Depth' => 1, 'ClassFilterType' => 'include', 'ClassFilterArray' => array( 'category' ),
                                         'SortBy' => array( 'name', true ) ) ) as $node )
        {
            $out[] = array( 'identifier' => basename( $node->attribute( 'url_alias' ) ), 'name' => $node->attribute( 'name' ),
                            'nodeId' => (int)$node->attribute( 'node_id' ), 'url' => self::url( $node ),
                            'canSubmit' => (bool)$node->checkAccess( 'create', $classID, $node->attribute( 'contentclass_id' ) ) );
        }
        return self::result( array( 'categories' => $out ) );
    }

    public function doStories()
    {
        $get = $this->request->get;
        $limit = isset( $get['limit'] ) ? max( 1, min( 50, (int)$get['limit'] ) ) : 20;
        $offset = isset( $get['offset'] ) ? max( 0, (int)$get['offset'] ) : 0;
        $parent = self::CATEGORY_ROOT;
        if ( isset( $get['category'] ) && $get['category'] !== '' )
        {
            $category = self::category( (string)$get['category'] );
            if ( !$category )
                return self::status( 404, array( 'error' => 'unknown_category' ) );
            $parent = (int)$category->attribute( 'node_id' );
        }
        $params = array( 'ClassFilterType' => 'include', 'ClassFilterArray' => explode( ',', self::STORY_CLASSES ),
                         'SortBy' => array( 'published', false ), 'Limit' => $limit, 'Offset' => $offset );
        $nodes = eZContentObjectTreeNode::subTreeByNodeID( $params, $parent );
        $out = array();
        foreach ( is_array( $nodes ) ? $nodes : array() as $node )
            $out[] = self::story( $node );
        return self::result( array( 'stories' => $out, 'limit' => $limit, 'offset' => $offset ) );
    }

    public function doSubmit()
    {
        $user = eZUser::currentUser();
        if ( !$user->isRegistered() )
            return self::status( 401, array( 'error' => 'sign_in_required' ) );
        $in = $this->input();
        $title = trim( (string)( $in['title'] ?? '' ) );
        $url = trim( (string)( $in['url'] ?? '' ) );
        $description = trim( (string)( $in['description'] ?? '' ) );
        $errors = array();
        if ( mb_strlen( $title ) < 3 || mb_strlen( $title ) > 255 )
            $errors['title'] = 'A title of 3 to 255 characters is required.';
        if ( !preg_match( '#^https?://#i', $url ) || filter_var( $url, FILTER_VALIDATE_URL ) === false || strlen( $url ) > 2000 )
            $errors['url'] = 'A valid http or https address is required.';
        if ( $description === '' || mb_strlen( $description ) > 5000 )
            $errors['description'] = 'A description of 1 to 5000 characters is required.';
        $category = self::category( (string)( $in['category'] ?? '' ) );
        if ( !$category )
            $errors['category'] = 'Unknown category: GET /api/digg/v1/categories lists them.';
        if ( $errors )
            return self::status( 400, array( 'error' => 'invalid', 'fields' => $errors ) );
        $class = eZContentClass::fetchByIdentifier( 'story' );
        if ( !$class || !$category->checkAccess( 'create', $class->attribute( 'id' ), $category->attribute( 'contentclass_id' ) ) )
            return self::status( 403, array( 'error' => 'access_denied', 'error_message' => 'You may not post a story in this category.' ) );
        $object = eZContentFunctions::createAndPublishObject( array(
            'parent_node_id' => (int)$category->attribute( 'node_id' ),
            'class_identifier' => 'story',
            'creator_id' => (int)$user->attribute( 'contentobject_id' ),
            'attributes' => array( 'title' => $title, 'link' => $url . '|' . $title, 'intro' => self::xmlText( $description ) ),
        ) );
        if ( !$object )
            return self::status( 500, array( 'error' => 'not_created' ) );
        $object = eZContentObject::fetch( (int)$object->attribute( 'id' ) );
        $node = $object ? $object->mainNode() : null;
        $answer = array( 'message' => 'Created', 'objectId' => (int)$object->attribute( 'id' ),
                         'status' => $node ? 'published' : 'pending' );
        if ( $node )
            $answer['story'] = self::story( $node );
        return self::status( 201, $answer );
    }

    public function doDigg()
    {
        return $this->vote( 0 );
    }

    public function doUndigg()
    {
        return $this->vote( 1 );
    }

    /**
     * The web vote: sevenx_digg's contextual/collectdigginformation with the story form's values.
     *
     * @param int $optionIndex 0 digg, 1 undigg (the order of the "diggs" attribute's options)
     */
    protected function vote( $optionIndex )
    {
        $user = eZUser::currentUser();
        if ( !$user->isRegistered() )
            return self::status( 401, array( 'error' => 'sign_in_required' ) );
        $access = $user->hasAccessTo( 'contextual', 'read' );
        if ( $access['accessWord'] === 'no' )
            return self::status( 403, array( 'error' => 'access_denied' ) );
        $object = eZContentObject::fetch( (int)$this->objectId );
        if ( !$object || !$object->attribute( 'can_read' ) )
            return self::status( 404, array( 'error' => 'not_found' ) );
        $dataMap = $object->dataMap();
        $node = $object->mainNode();
        if ( !isset( $dataMap['diggs'] ) || !$node )
            return self::status( 400, array( 'error' => 'not_votable' ) );
        $attribute = $dataMap['diggs'];
        $content = $attribute->content();
        $options = is_object( $content ) && $content->hasAttribute( 'option_list' ) ? array_values( $content->attribute( 'option_list' ) ) : array();
        if ( !isset( $options[$optionIndex] ) )
            return self::status( 400, array( 'error' => 'not_votable' ) );

        $saved = $_POST;
        $_POST = array( 'ActionCollectDiggInformation' => 'digg',
                        'ContentObjectID' => (int)$object->attribute( 'id' ),
                        'ContentNodeID' => (int)$node->attribute( 'node_id' ),
                        'ViewMode' => 'full',
                        'collection_redirect' => '/',
                        'ContentObjectAttribute_data_option_value_' . $attribute->attribute( 'id' ) => $options[$optionIndex]['id'] );
        // the REST kernel does not set up the module repositories the web front controller does: sevenx_digg's
        // contextual module is found only once they are
        $module = eZModule::exists( 'contextual' );
        if ( !$module )
        {
            eZModule::setGlobalPathList( eZModule::activeModuleRepositories() );
            $module = eZModule::exists( 'contextual' );
        }
        if ( !$module )
        {
            $_POST = $saved;
            eZDebug::writeError( 'The module contextual (sevenx_digg) is not available to the REST request', __METHOD__ );
            return self::status( 503, array( 'error' => 'vote_unavailable' ) );
        }
        $result = $module->run( 'collectdigginformation', array() );
        $_POST = $saved;
        if ( is_array( $result ) && isset( $result['content'] ) )
        {
            eZDebug::writeError( 'The vote view answered a page instead of recording: ' . substr( trim( strip_tags( (string)$result['content'] ) ), 0, 300 ), __METHOD__ );
            return self::status( 409, array( 'error' => 'not_recorded' ) );
        }

        $state = self::memberVote( $object, $attribute, $options );
        return self::result( array( 'objectId' => (int)$object->attribute( 'id' ), 'vote' => $state,
                                    'diggs' => self::diggCount( $object, $attribute, $options ) ) );
    }

    /** The member's current vote on the story: digg, undigg or none */
    protected static function memberVote( eZContentObject $object, eZContentObjectAttribute $attribute, array $options )
    {
        $collection = DiggInfoCollection::fetchByUserIdentifier( DiggInfoCollection::currentUserIdentifier(), $object->attribute( 'id' ) );
        if ( !$collection )
            return 'none';
        $value = DiggInfoCollectionAttribute::fetchByObjectAttributeID( $collection->attribute( 'id' ), $attribute->attribute( 'id' ) );
        if ( !$value )
            return 'none';
        foreach ( $options as $option )
            if ( (string)$option['id'] === (string)$value->attribute( 'data_int' ) )
                return (string)$option['value'];
        return 'none';
    }

    /** The story's votes by option, as the story page counts them (its "diggs" figure is the digg option's count) */
    protected static function diggCount( eZContentObject $object, eZContentObjectAttribute $attribute, array $options )
    {
        $counts = DiggInfoCollection::fetchCountList( (int)$attribute->attribute( 'id' ) );
        $byOption = array();
        foreach ( $options as $option )
            $byOption[(string)$option['value']] = isset( $counts[$option['id']] ) ? (int)$counts[$option['id']] : 0;
        return $byOption;
    }

    protected static function story( eZContentObjectTreeNode $node )
    {
        $dataMap = $node->dataMap();
        $link = isset( $dataMap['link'] ) ? $dataMap['link']->content() : '';
        return array( 'objectId' => (int)$node->attribute( 'contentobject_id' ), 'nodeId' => (int)$node->attribute( 'node_id' ),
                      'class' => $node->attribute( 'class_identifier' ), 'title' => $node->attribute( 'name' ),
                      'link' => is_string( $link ) ? $link : '', 'url' => self::url( $node ),
                      'category' => basename( (string)$node->fetchParent()->attribute( 'url_alias' ) ),
                      'published' => date( 'c', (int)$node->object()->attribute( 'published' ) ) );
    }

    /** A category by its identifier (news, c/news) or node id; false when it is not a category below "c" */
    protected static function category( $name )
    {
        $name = strtolower( trim( $name, " /" ) );
        $name = preg_replace( '#^c/#', '', $name );
        if ( $name === '' )
            return false;
        $root = eZContentObjectTreeNode::fetch( self::CATEGORY_ROOT );
        if ( !$root )
            return false;
        foreach ( $root->subTree( array( 'Depth' => 1, 'ClassFilterType' => 'include', 'ClassFilterArray' => array( 'category' ) ) ) as $node )
        {
            if ( ( ctype_digit( $name ) && (int)$name === (int)$node->attribute( 'node_id' ) )
                 || strtolower( basename( (string)$node->attribute( 'url_alias' ) ) ) === $name )
                return $node;
        }
        return false;
    }

    protected static function url( eZContentObjectTreeNode $node )
    {
        $url = $node->attribute( 'url_alias' );
        eZURI::transformURI( $url, false, 'full' );
        return $url;
    }

    /** Plain text as the ezxmltext input of a story's intro: one paragraph per blank-line separated block */
    protected static function xmlText( $text )
    {
        $paragraphs = '';
        foreach ( preg_split( "/\r?\n\s*\r?\n/", $text ) as $block )
            if ( trim( $block ) !== '' )
                $paragraphs .= '<paragraph>' . htmlspecialchars( trim( $block ), ENT_XML1 | ENT_QUOTES, 'UTF-8' ) . '</paragraph>';
        return '<?xml version="1.0" encoding="utf-8"?>' . "\n"
             . '<section xmlns:image="http://ez.no/namespaces/ezpublish3/image/" xmlns:xhtml="http://ez.no/namespaces/ezpublish3/xhtml/" xmlns:custom="http://ez.no/namespaces/ezpublish3/custom/">'
             . $paragraphs . '</section>' . "\n";
    }

    /** Form fields, or a JSON object body */
    protected function input()
    {
        $in = is_array( $this->request->post ) ? $this->request->post : array();
        $body = is_string( $this->request->body ) ? trim( $this->request->body ) : '';
        if ( !$in && $body !== '' && $body[0] === '{' )
        {
            $json = json_decode( $body, true );
            if ( is_array( $json ) )
                $in = $json;
        }
        return $in;
    }

    protected static function result( array $data )
    {
        $result = new ezpRestMvcResult();
        $result->variables = $data;
        return $result;
    }

    protected static function status( $code, array $body )
    {
        $result = new ezpRestMvcResult();
        $result->status = new ezpRestStatusResponse( (int)$code, $body );
        return $result;
    }
}

?>
