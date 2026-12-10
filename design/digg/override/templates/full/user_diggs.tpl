{* User Diggs Folder - Full view: the stories the member (the parent user) has dugg, paged *}

{set-block scope=root variable=cache_ttl}86400{/set-block}

{def $childNodes = array()}

{* include uri='design:parts/page_header_google_ads.tpl' *}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-folder">
    	 {include uri='design:parts/page_nav_sidebar.tpl' current_node=$node}

	 <div class="attribute-short">
	 <h1>Dugg Stories</h1>
	 </div>

        <div class="attribute-header">
            {*<h2>{$node.data_map.user_account.content.login|wash}</h2> *}
            <h3>From {$node.parent.data_map.first_name.content|wash} {$node.parent.data_map.last_name.content|wash}</h3> aka {$node.parent.data_map.user_account.content.login|wash}
        </div>
        <p class="date">
             Joined: {$node.parent.object.published|l10n(shortdatetime)}
        </p>

	<div class="">
	{* def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
	     $rssfeed = $rssfeedlist.0
     	     $has_rssfeed = is_object( $rssfeed )}

	{if $has_rssfeed}
	     {def $rssfeed_uri = $rssfeed.access_url
	          $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," user submited stories via user driven ATOM Feed. Subscribe to this rss feed for notifications of new content from this user.")
	     $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
	     <div id="rssBanner">
	         <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}"><img id="rssIconImage" src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}" /></a>
	     </div>
	{/if *}

        {* if $node.object.data_map.signature.has_content}
        <div class="attribute-short">
            {attribute_view_gui attribute=$node.data_map.signature}
        </div>
        {/if *}

        {if $node.parent.object.data_map.image.has_content}
        <div class="attribute-profile-image">
            {attribute_view_gui attribute=$node.parent.data_map.image image_class="large"}
        </div>
        {/if}

	{*if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if $node.object.data_map.short_description.has_content}
                <div class="attribute-short">
                    {attribute_view_gui attribute=$node.data_map.short_description}
                </div>
            {/if}
        {/if *}


        {if cond( is_set( $node.object.data_map.description ), $node.object.data_map.description.has_content )}
            <div class="attribute-long">
                {attribute_view_gui attribute=$node.data_map.description}
            </div>
        {/if}

        {* Fetched by the member's votes (extended filter DiggCloneDuggByMember), not by scanning
           the newest stories of the site, so every page holds a full page of dugg stories. *}
        <div class="member-stories-section">
            <h2><a href={$node.parent.url_alias|ezurl()}>Profile</a></h2>
            {include uri='design:parts/member_stories.tpl'
                     mode='dugg'
                     member_id=$node.parent.contentobject_id
                     limit=10
                     offset=first_set( $view_parameters.offset, 0 )
                     page_uri=$node.url_alias
                     more_uri=false()
                     current_node=$node}
        </div>
    </div>
</div>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>