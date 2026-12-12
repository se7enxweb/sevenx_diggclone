<?php
/**
 * DiggClonePageState without a database or the kernel: the vote markers keep the form that fits the reader, the
 * member markers take the member's values (or nothing), and object ids are read from the shapes the story lists use.
 *   php tests/page-state.php                                                                        Exit 0 on PASS.
 *
 * @copyright Copyright (C) 2024 - 2026 7x. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 */
require dirname( __DIR__ ) . '/classes/diggclonepagestate.php';
$fail = 0;
$check = function ( $ok, $what ) use ( &$fail )
{
    echo ( $ok ? 'PASS ' : 'FAIL ' ), $what, "\n";
    if ( !$ok )
        $fail++;
};
$widget = function ( $id )
{
    return "<form><!--dcv:$id:up--><i>r-up-$id</i><!--/dcv--><!--dcv:$id:dn--><i>r-dn-$id</i><!--/dcv-->"
         . "<ul><!--dcv:$id:up--><li>digg it $id</li><!--/dcv-->\n<!--dcv:$id:dn--><li>undigg $id</li><!--/dcv--></ul></form>";
};
$page = $widget( 11 ) . $widget( 22 ) . '<a href="<!--dcm:profile_url-->">profile</a><input value="<!--dcm:object_id-->">';

$check( DiggClonePageState::markedObjectIDs( $page ) === array( 11, 22 ), 'marked object ids' );
$anon = DiggClonePageState::apply( $page, array() );
$check( strpos( $anon, 'digg it 11' ) && strpos( $anon, 'digg it 22' ) && !strpos( $anon, 'undigg' ), 'nobody dugg: digg it everywhere' );
$check( strpos( $anon, '<!--d' ) === false, 'no marker left' );
$check( strpos( $anon, 'href=""' ) !== false && strpos( $anon, 'value=""' ) !== false, 'member markers empty without a member' );
$one = DiggClonePageState::apply( $page, array( 22 ), array( 'profile_url' => '/users/a', 'object_id' => 77 ) );
$check( strpos( $one, 'digg it 11' ) && strpos( $one, 'undigg 22' ) && !strpos( $one, 'digg it 22' ) && !strpos( $one, 'undigg 11' ), 'dugg 22 only: undigg for 22, digg it for 11' );
$check( strpos( $one, 'r-dn-22' ) && strpos( $one, 'r-up-11' ) && !strpos( $one, 'r-up-22' ), 'the redirect fits the form' );
$check( strpos( $one, 'href="/users/a"' ) && strpos( $one, 'value="77"' ), 'member markers filled in' );
$check( DiggClonePageState::apply( 'plain', array( 1 ) ) === 'plain', 'markup without markers unchanged' );
$check( DiggClonePageState::objectIDs( array( 5, '6', array( 3, 7 ), 0, -2, 5 ) ) === array( 5, 6 ), 'object ids: scalars, no zero, negative or plain arrays, unique' );
echo $fail ? "FAIL\n" : "PASS\n";
exit( $fail ? 1 : 0 );
