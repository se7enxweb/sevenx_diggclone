<?php /* #?ini charset="utf-8"?

# digg.one activity figures and category cards (owner request 2026-12-09): classes/sevenxdiggclonestats.php,
# full/category_index.tpl (/c), parts/digg_category_card.tpl.
[CategoryCards]
# The categories are the category children of this node (/c)
RootNodeID=687
# Classes counted as stories, and the comment class
StoryClasses[]
StoryClasses[]=story
StoryClasses[]=youtube_video
StoryClasses[]=instagram_video
CommentClass=comment
# The icon of a category, by the last part of its URL (images/categories/<file> of design digg). The icons are
# slashnews.earth's category icons, copied into this design.
DefaultIcon=news.png
Icon[]
Icon[ads]=advertising.png
Icon[amd]=amd.png
Icon[android]=android.png
Icon[apple]=applelaptop.png
Icon[apps]=cellphones.png
Icon[artificial-intelligence]=ai.png
Icon[books]=books.png
Icon[bugs-debugging]=bug.png
Icon[build]=build.png
Icon[business]=business.png
Icon[canada]=canada.png
Icon[china]=china.png
Icon[chrome]=chrome.png
Icon[classifieds]=business.png
Icon[cloud]=cloud.png
Icon[commodore]=commodore.png
Icon[cryptocurrency]=bitcoin.png
Icon[cybercrime]=crime.png
Icon[deals]=money.png
Icon[democrats]=democrats.png
Icon[design]=graphics.png
Icon[digg]=digg-dot-com.webp
Icon[diggclone]=diggclone.webp
Icon[earth-science]=earth.png
Icon[education]=education.png
Icon[encryption]=encryption.png
Icon[energy]=power.png
Icon[european-union]=eu.png
Icon[events]=news.png
Icon[exponential]=exponential.png
Icon[facebook]=facebook.png
Icon[finance]=money.png
Icon[firefox]=firefox.png
Icon[food]=food.jpg
Icon[fps-games]=fps.png
Icon[gaming]=games.png
Icon[gnu]=gnu.png
Icon[google]=google.png
Icon[government]=government.png
Icon[graphics]=graphics.png
Icon[hardware]=hardware.png
Icon[health]=medicine.png
Icon[humor]=humor.png
Icon[idle]=idle.png
Icon[images]=idle.png
Icon[internet]=internet.png
Icon[ios]=ios.png
Icon[iphone]=iphone.png
Icon[it]=it.png
Icon[java]=java.png
Icon[jobs]=it.png
Icon[legal]=court.png
Icon[links]=internet.png
Icon[linux]=linux.png
Icon[linux-unix]=linux.png
Icon[macos]=macosx.png
Icon[mars]=mars.png
Icon[mathematics]=math.png
Icon[memes]=humor.png
Icon[microsoft]=microsoft.png
Icon[military]=military.png
Icon[mobile]=cellphones.png
Icon[mods]=build.png
Icon[movies]=movies.png
Icon[music]=music.png
Icon[nasa]=mars.png
Icon[news]=news.png
Icon[open-source]=opensource.png
Icon[operating-systems]=os.png
Icon[oracle]=oracle.png
Icon[piracy]=piracy.png
Icon[privacy]=privacy.png
Icon[programming]=programming.png
Icon[python]=python.png
Icon[republicans]=republicans.png
Icon[robotics]=robot.png
Icon[robots]=robot.png
Icon[sci-fi]=scifi.png
Icon[science]=science.png
Icon[security]=security.png
Icon[social-media]=social.png
Icon[software]=software.png
Icon[space]=space.png
Icon[star-wars]=starwars.png
Icon[supercomputing]=supercomputing.png
Icon[technology]=technology.png
Icon[television]=tv.png
Icon[transportation]=transportation.png
Icon[tv]=tv.png
Icon[ubuntu]=ubuntu.png
Icon[united-kingdom]=uk.png
Icon[united-states]=usa.png
Icon[videos]=tv.png
Icon[virtualization]=virtualization.png
Icon[visuals]=graphics.png
Icon[web-services]=internet.png
Icon[wikipedia]=wikipedia.png
Icon[windows]=windows.png
Icon[wireless]=wireless.png
Icon[worldnews]=news.png
Icon[xbox]=xbox.png
Icon[yro]=court.png

[Members]
# The member directory, /users/members (owner request 2026-12-10; full/members.tpl, fetch( 'diggstats', 'members' ),
# classes/sevenxdiggclonestats.php directory()): the members below this node, of this class; the page's address (the
# filter form without JavaScript, diggcat/members, redirects there)
RootNodeID=12
UserClass=user
PageURL=/users/members
# Members per page
PageLimit=30

[Rankings]
# Accounts left out of every ranking and member list (owner request 2026-12-10): /tools/top-users (top submitters,
# top commenters: counts and ranks), the submitter rank on story lines, a category's most active members and the
# member directory (/users/members). The anonymous user is always left out. classes/sevenxdiggclonestats.php
# excludedUserIDs().
# User object ids
ExcludedUserIDs[]
ExcludedUserIDs[]=14
# Every user below these group nodes (13: Administrator users)
ExcludedGroupNodeIDs[]
ExcludedGroupNodeIDs[]=13

[Follow]
# Members follow categories (classes/sevenxdiggclonecategoryfollow.php, module diggcat): true or false
Enabled=true
*/ ?>
