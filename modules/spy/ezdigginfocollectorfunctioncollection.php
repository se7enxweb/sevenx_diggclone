<?php
/**
 * File containing the eZDiggInfocollectorFunctionCollection class.
 *
 * @copyright Copyright (C) eZ Systems AS. All rights reserved.
 * @license For full copyright and license information view LICENSE file distributed with this source code.
 * @version //autogentag//
 * @package kernel
 */

/*!
  \class eZDiggInfocollectorFunctionCollection ezinfocollectorfunctioncollection.php
  \brief The class eZDiggInfocollectorFunctionCollection does

*/

class eZDiggInfocollectorFunctionCollection
{
    static public function fetchCollectedInfoCount( $objectAttributeID, $objectID, $value, $creatorID = false, $userIdentifier = false )
    {
        if ( $objectAttributeID )
            $count = DiggInfoCollection::fetchCountForAttribute( $objectAttributeID, $value );
        else
            $count = DiggInfoCollection::fetchCollectionsCount( $objectID, $creatorID, $userIdentifier );
        return array( 'result' => $count );
    }

    static public function fetchCollectedInfoCountList( $objectAttributeID )
    {
        $count = DiggInfoCollection::fetchCountList( $objectAttributeID );
        return array( 'result' => $count );
    }

    static public function fetchCollectedDiggInfoCountList( $objectAttributeID )
    {
        $count = DiggInfoCollection::fetchCountList( $objectAttributeID );

        return array( 'result' => $count );
    }

    static public function fetchCollectedInfoCollection( $collectionID, $contentObjectID )
    {
        $collection = false;
        if ( $collectionID )
            $collection = DiggInfoCollection::fetch( $collectionID );
        else if ( $contentObjectID )
        {
            $userIdentifier = DiggInfoCollection::currentUserIdentifier();
            $collection = DiggInfoCollection::fetchByUserIdentifier( $userIdentifier, $contentObjectID );
        }
        return array( 'result' => $collection );
    }

    static public function fetchCollectionsList( $objectID = false, $creatorID = false, $userIdentifier = false, $limit = false, $offset = false, $sortBy = false )
    {
        $collection = DiggInfoCollection::fetchCollectionsList( $objectID,
                                                                     $creatorID,
                                                                     $userIdentifier,
                                                                     array( 'limit' => $limit, 'offset' => $offset ),
                                                                     $sortBy
                                                                   );
        return array( 'result' => $collection );
     }


}

?>
