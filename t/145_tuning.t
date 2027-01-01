#!/usr/bin/perl

# Keys derived from fret positions must use the current tuning, also
# after the tuning has been changed (e.g. another instrument selected
# in a long-running GUI session).

use strict;
use warnings;
use utf8;

use ChordPro::Testing;
use ChordPro::Chords;

plan tests => 2;

# Chord with root C, not in the built-in keys table, so the keys are
# derived from the frets.
sub keys_for_frets {
    my $info = { frets => [ @_ ], base => 1, root_ord => 0 };
    [ sort { $a <=> $b } @{ ChordPro::Chords::get_keys($info) } ];
}

ChordPro::Chords::set_tuning( { tuning => [ qw( E2 A2 D3 G3 B3 E4 ) ] } );
is_deeply( keys_for_frets( -1, 3, 2, 0, 1, 0 ), [ 0, 4, 7 ],
	   "Guitar C (x32010)" );

ChordPro::Chords::set_tuning( { tuning => [ qw( G4 C4 E4 A4 ) ] } );
is_deeply( keys_for_frets( 0, 0, 0, 3 ), [ 0, 4, 7 ],
	   "Ukulele C (0003) after guitar" );
