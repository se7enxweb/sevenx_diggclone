{* Folder - Full view *}
{*
<div id="google-broad"><div>

<script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-pub-7402149281256266"
     crossorigin="anonymous"></script>

<script type="text/javascript"><!--
google_ad_client = "pub-7489042062340760";
google_ad_width = 728;
google_ad_height = 90;
google_ad_format = "728x90_as";
google_ad_type = "text";
google_ad_channel ="4567327683";
google_color_border = "F7F8FB";
google_color_bg = "F7F8FB";
google_color_link = "0033CC";
google_color_url = "0066CC";
google_color_text = "666666";
//--></script>
<script type="text/javascript" src="http://web.archive.org/web/20051102024325js_/http://pagead2.googlesyndication.com/pagead/show_ads.js">
</script><iframe name="google_ads_frame" src="http://web.archive.org/web/20051031234719/http://pagead2.googlesyndication.com/pagead/ads?client=ca-pub-7489042062340760&amp;dt=1130899405024&amp;lmt=1726943802&amp;format=728x90_as&amp;output=html&amp;channel=4567327683&amp;url=http%3A%2F%2Fdigg.one%2F&amp;color_bg=F7F8FB&amp;color_text=666666&amp;color_link=0033CC&amp;color_url=0066CC&amp;color_border=F7F8FB&amp;ad_type=text&amp;cc=100&amp;u_h=1440&amp;u_w=2560&amp;u_ah=1415&amp;u_aw=2521&amp;u_cd=30&amp;u_his=12&amp;u_nplug=6&amp;u_nmime=6" marginwidth="0" marginheight="0" vspace="0" hspace="0" allowtransparency="true" scrolling="no" data-ruffle-polyfilled="" width="728" height="90" frameborder="0"><img height="1" width="1" border="0" src="http://web.archive.org/web/20051031234719/http://pagead2.googlesyndication.com/pagead/imp.gif?event=noiframe&client=ca-pub-7489042062340760&dt=1130899405024&lmt=1726943802&format=728x90_as&output=html&channel=4567327683&url=http%3A%2F%2Fdigg.one%2F&color_bg=F7F8FB&color_text=666666&color_link=0033CC&color_url=0066CC&color_border=F7F8FB&ad_type=text&cc=100&u_h=1440&u_w=2560&u_ah=1415&u_aw=2521&u_cd=30&u_his=12&u_nplug=6&u_nmime=6" /></iframe>

</div></div>
*}

{* an hour (was a day): the activity figures below change with every story, digg and comment (owner request 2026-12-09) *}
{set-block scope=root variable=cache_ttl}3600{/set-block}
{def $childNodes = array()}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    {* digg-dark-ok: this page has a dark mode (stylesheets/digg_theme.css; owner request 2026-12-09) *}
    <div class="class-folder digg-dark-ok">
         <p>
    	 <div id="sidebar"><div class="note-temp" id="note-temp">
	 <p><strong>What's Digg?</strong>
	 Digg is a technology news website that employs non-hierarchical editorial control. With digg, users submit stories for review, but rather than allowing an editor to decide which stories go on the homepage, the users do. <a href="https://digg.one/about">Learn more</a>.</p>
	 </div>
	 <ul class="main-menu"><li id="main-digg"><a href="https://digg.one/all/upcoming">digg for stories <img src={"digg/digger.png"|ezimage()} alt="" width="40" height="40"></a></li>

	 <li id="main-submit"><a onclick="document.getElementById('btn-submit').click(); return false;" href="https://digg.one/submit">navigate to a category and submit a new story</a></li>
	 <li class="side-boxed"><div class="boxed">

<div>
{*<span>recently promoted stories:</span>*}
<span>categories for stories:</span>

<ul class="column-list">
          <li><a href="https://digg.one/c">all</a></li>

          <li><a href="https://digg.one/c/news">news</a></li>
	  <li><a href="https://digg.one/c/apple">apple</a></li>
	  <li><a href="https://digg.one/c/deals">deals</a></li>
	  <li><a href="https://digg.one/c/design">design</a></li>
	  <li><a href="https://digg.one/c/exponential">exponential</a></li>
	  <li><a href="https://digg.one/c/gaming">gaming</a></li>
	  <li><a href="https://digg.one/c/hardware">hardware</a></li>
	  <li><a href="https://digg.one/c/images">images</a></li>
	  <li><a href="https://digg.one/c/links">links</a></li>
	  <li><a href="https://digg.one/c/linux-unix">linux/unix</a></li>
	  <li><a href="https://digg.one/c/mods">mods</a></li>
	  <li><a href="https://digg.one/c/movies">movies</a></li>
	  <li><a href="https://digg.one/c/music">music</a></li>
	  <li><a href="https://digg.one/c/programming">programming</a></li>
	  <li><a href="https://digg.one/c/robots">robots</a></li>
	  <li><a href="https://digg.one/c/science">science</a></li>
	  <li><a href="https://digg.one/c/security">security</a></li>
	  <li><a href="https://digg.one/c/software">software</a></li>
	  <li><a href="https://digg.one/c/technology">technology</a></li>
         </ul><br class="dc-clear"></div></div></li>
{*	 <li class="menu-item">
	 <span id="bubble">digg&nbsp;podcast:<a href="http://web.archive.org/web/20051102024325/http://phobos.apple.com/WebObjects/MZStore.woa/wa/viewPodcast?id=76140881&amp;s=143441" id="p1">itunes</a> <a href="http://web.archive.org/web/20051102024325/http://odeo.com/channel/4565/view" id="p2">odeo</a> <a href="http://web.archive.org/web/20051102024325/http://feeds.feedburner.com/diggnation" id="p3">feed</a></span></li> *}

{*
<li><a href="https://digg.one/c/jshomepageedit">add digg news to your site</a></li>
<li><a href="https://digg.one/spy">digg spy</a></li>
*}
<li><a href="https://digg.one/spy">digg spy</a></li>
<li><a href="https://digg.one/topstories">top stories</a></li>
<li><a href="https://digg.one/topusers">top users</a></li>
<li><a href="https://digg.one/content/search">search</a></li>
<li><a href="https://digg.one/c/news">digg news</a></li>
<li><a href="https://digg.one/c/content/contact-form">report a website bug</a></li>
</ul>

<a href="https://digg.one/rss/feed/digg" class="rss">front page stories in Atom<img src={"digg/atom.gif"|ezimage()} alt="Atom" width="29" height="14"></a>
</div>

    	 <div class="attribute-short">
	 {* <p>Welcome to Digg [Sigma] social networking news website where the news is user submitted and moderated. Start voting for your favorite stories on <a href="/all" target="_self">/all</a>/<a href="/all/upcoming" target="_self">upcoming</a></p><p><b>Instructions</b>: <a href="/user/register" target="_self">Signup</a> or <a href="/user/login" target="_self">login</a> and then <b><i>navigate to a sub </i></b><u><a href="/c" target="_self">category</a></u> to be able to submit your own unique news story for others to digg (vote) with their diggs!</p> *}
	 <h1>Profile</h1>
	 </div>


        <div class="attribute-header">
            {*<h2>{$node.data_map.user_account.content.login|wash}</h2> *}
            <h3>{$node.data_map.first_name.content|wash} {$node.data_map.last_name.content|wash}</h3>
        </div>
        <p class="date">
             Joined: {$node.object.published|l10n(shortdatetime)}
        </p>
        {* activity figures (owner request 2026-12-09) *}
        {include uri='design:parts/digg_member_stats.tpl' user_id=$node.contentobject_id since=$node.object.published}
        {* followers and the Follow button (owner request 2026-12-10); the state is set by javascript/digg_category_cards.js,
           the page is view-cached for everybody with the same roles *}
        {def $dm_profile=fetch( 'diggstats', 'member', hash( 'user_id', $node.contentobject_id ) )}
        <div class="dc-scope dm-profile-follow"><span class="dm-followers" data-dm-followers="{$node.contentobject_id}">{$dm_profile.followers} follower{if $dm_profile.followers|ne( 1 )}s{/if}</span>
        {include uri='design:parts/digg_member_follow_button.tpl' member_id=$node.contentobject_id name=$node.name signed_in=fetch( 'user', 'current_user' ).is_logged_in followed=false() back=concat( '/', $node.url_alias )}
        </div>
        {undef $dm_profile}

	<div class="">
	{def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
	     $rssfeed = $rssfeedlist.0
     	     $has_rssfeed = is_object( $rssfeed )}

	{if $has_rssfeed}
	     {def $rssfeed_uri = $rssfeed.access_url
	          $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," user submited stories via user driven ATOM Feed. Subscribe to this rss feed for notifications of new content from this user.")
	     $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
	     <div id="rssBanner">
	         <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}"><img id="rssIconImage" src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}" /></a>
	     </div>
	{/if}

        {if $node.object.data_map.signature.has_content}
        <div class="attribute-short">
            {attribute_view_gui attribute=$node.data_map.signature}
        </div>
        {/if}

        {if $node.object.data_map.image.has_content}
        <div class="attribute-profile-image">
            {attribute_view_gui attribute=$node.data_map.image image_class="large"}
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


        {* The member's dugg and submitted stories. Both lists are fetched by the member (votes, owner),
           not by the nodes below the profile: older members' stories have no location there. *}
        {def $member_diggs_uri = concat( $node.url_alias, '/diggs' )
             $member_submitted_uri = concat( $node.url_alias, '/submitted' )}
        {foreach $node.children as $member_child}
            {if eq( $member_child.class_identifier, 'folder' )}
                {set $member_diggs_uri = $member_child.url_alias}
            {elseif eq( $member_child.class_identifier, 'category' )}
                {set $member_submitted_uri = $member_child.url_alias}
            {/if}
        {/foreach}

        <div class="member-stories-section">
            <h2><a href={$member_diggs_uri|ezurl()}>Dugg Stories</a></h2>
            {include uri='design:parts/member_stories.tpl'
                     mode='dugg'
                     member_id=$node.contentobject_id
                     limit=10
                     offset=0
                     page_uri=false()
                     more_uri=$member_diggs_uri
                     current_node=$node}
        </div>

        <div class="member-stories-section">
            <h2><a href={$member_submitted_uri|ezurl()}>Submitted Stories</a></h2>
            {if $node.node_id|eq( 828 )}
            <form name="children" method="post" action={'content/action'|ezurl}>
            <input type="hidden" name="ContentNodeID" value="{$node.node_id}" />
            <input type="hidden" name="ContentObjectID" value="{$node.contentobject_id}" />
            <input type="hidden" name="NodeID" value="{$node.node_id}" />
            <input type="hidden" name="ClassID" value="31" />
            <input type="submit" name="NewButton" value="Upload New Story Image" id="btn-submit" />
            </form>
            {/if}
            {include uri='design:parts/member_stories.tpl'
                     mode='submitted'
                     member_id=$node.contentobject_id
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