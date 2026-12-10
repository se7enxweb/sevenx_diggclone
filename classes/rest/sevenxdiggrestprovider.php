<?php
/**
 * digg.one's REST routes for members' own agents (/api/digg/v1/...), registered in rest.ini
 * [ApiProvider] ProviderClass[digg]=sevenxDiggRestProvider. A personal API key (Authorization: Bearer expk_...)
 * runs each request as its member, within the key's scopes and never beyond the member's own policies:
 *   GET  /api/digg/v1/categories                   read     the categories a story can be posted in
 *   GET  /api/digg/v1/stories[?category=&limit=&offset=]  read  the newest stories
 *   POST /api/digg/v1/story/submit                 publish  title, url, category, description
 *   POST /api/digg/v1/story/:objectId/digg         vote     the member's digg
 *   POST /api/digg/v1/story/:objectId/undigg       vote     takes the member's digg back
 * Guide: doc/build-your-own-agent.md.
 *
 * @copyright Copyright (C) 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 */
class sevenxDiggRestProvider implements ezpRestProviderInterface
{
    public function getRoutes()
    {
        return array(
            'sevenxDiggCategories' => new ezpRestVersionedRoute(
                new ezpMvcRailsRoute( '/categories', 'sevenxDiggRestController', array( 'http-get' => 'categories' ) ), 1 ),
            'sevenxDiggStories' => new ezpRestVersionedRoute(
                new ezpMvcRailsRoute( '/stories', 'sevenxDiggRestController', array( 'http-get' => 'stories' ) ), 1 ),
            'sevenxDiggSubmit' => new ezpRestVersionedRoute(
                new ezpMvcRailsRoute( '/story/submit', 'sevenxDiggRestController', array( 'http-post' => 'submit' ) ), 1 ),
            'sevenxDiggDigg' => new ezpRestVersionedRoute(
                new ezpMvcRailsRoute( '/story/:objectId/digg', 'sevenxDiggRestController', array( 'http-post' => 'digg' ) ), 1 ),
            'sevenxDiggUndigg' => new ezpRestVersionedRoute(
                new ezpMvcRailsRoute( '/story/:objectId/undigg', 'sevenxDiggRestController', array( 'http-post' => 'undigg' ) ), 1 ),
        );
    }

    public function getViewController()
    {
        return new sevenxDiggRestViewController();
    }
}

?>
