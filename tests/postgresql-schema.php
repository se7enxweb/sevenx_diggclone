<?php
/**
 * The PostgreSQL table definitions in sql/postgresql/ against a real server (no kernel needed):
 *   DIGG_TEST_PGSQL='{"server":"/var/run/postgresql","port":"5432","user":"root","password":"","database":"xne_test_digg_pg"}' php tests/postgresql-schema.php
 * The database must exist and its name end in _test or start with xne_test_ (its tables of these files are dropped).
 * Every file runs twice (each statement can run again); every table takes a row of defaults, its id from the sequence
 * the kernel's PostgreSQL driver names (<table>_id_seq); every unique index refuses a second equal row. Exit 0 on PASS.
 *
 * @copyright Copyright (C) 1998 - 2026 7x and the Exponential Foundation. All rights reserved.
 * @license GNU General Public License v2.0 (or any later version)
 */
$c = json_decode( (string)getenv( 'DIGG_TEST_PGSQL' ), true );
if ( !is_array( $c ) || !preg_match( '/(^xne_test_|_test$)/', (string)( $c['database'] ?? '' ) ) )
{
    fwrite( STDERR, "DIGG_TEST_PGSQL must name a test database (xne_test_* or *_test)\n" );
    exit( 2 );
}
$pdo = new PDO( 'pgsql:host=' . $c['server'] . ';port=' . ( $c['port'] ?? '5432' ) . ';dbname=' . $c['database'], $c['user'], $c['password'] ?? '' );
$pdo->setAttribute( PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION );
$fail = 0;
$check = function ( $ok, $what ) use ( &$fail )
{
    echo ( $ok ? 'PASS ' : 'FAIL ' ), $what, "\n";
    if ( !$ok )
        $fail++;
};
foreach ( glob( dirname( __DIR__ ) . '/sql/postgresql/*.sql' ) as $file )
{
    $sql = (string)file_get_contents( $file );
    preg_match_all( '/CREATE TABLE IF NOT EXISTS (\w+)/', $sql, $m );
    foreach ( $m[1] as $t )
        $pdo->exec( "DROP TABLE IF EXISTS $t CASCADE; DROP SEQUENCE IF EXISTS {$t}_id_seq" );
    $pdo->exec( $sql );
    $pdo->exec( $sql );
    $check( true, basename( $file ) . ' runs twice' );
    foreach ( $m[1] as $t )
    {
        $hasId = (bool)$pdo->query( "SELECT 1 FROM information_schema.columns WHERE table_name = '$t' AND column_name = 'id'" )->fetchColumn();
        if ( $hasId )
        {
            $id = $pdo->query( "INSERT INTO $t DEFAULT VALUES RETURNING id" )->fetchColumn();
            $check( (int)$id === 1 && (int)$pdo->query( "SELECT currval('{$t}_id_seq')" )->fetchColumn() === 1, "$t: id from {$t}_id_seq" );
        }
        else
        {
            $pdo->exec( "INSERT INTO $t DEFAULT VALUES" );
            $check( true, "$t: a row of defaults" );
        }
        $uniques = $pdo->query( "SELECT indexname FROM pg_indexes WHERE tablename = '$t' AND indexdef LIKE 'CREATE UNIQUE INDEX%' AND indexname NOT LIKE '%_pkey'" )->fetchAll( PDO::FETCH_COLUMN );
        foreach ( $uniques as $u )
        {
            try
            {
                $pdo->exec( $hasId ? "INSERT INTO $t DEFAULT VALUES" : "INSERT INTO $t DEFAULT VALUES" );
                $check( false, "$t: $u refuses a second equal row" );
            }
            catch ( PDOException $e )
            {
                $check( $e->getCode() === '23505', "$t: $u refuses a second equal row" );
            }
        }
        if ( !$hasId )
        {
            try
            {
                $pdo->exec( "INSERT INTO $t DEFAULT VALUES" );
                $check( false, "$t: the primary key refuses a second equal row" );
            }
            catch ( PDOException $e )
            {
                $check( $e->getCode() === '23505', "$t: the primary key refuses a second equal row" );
            }
        }
        $pdo->exec( "DROP TABLE $t CASCADE" );
        $pdo->exec( "DROP SEQUENCE IF EXISTS {$t}_id_seq" );
    }
}
echo $fail ? "FAIL: $fail\n" : "PASS\n";
exit( $fail ? 1 : 0 );
