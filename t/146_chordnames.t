#!/usr/bin/perl

# Redefining a config chord, e.g. when the config is loaded again in a
# long-running GUI session, must not list the chord name twice.

use strict;
use warnings;
use utf8;

use ChordPro::Testing;
use ChordPro::Chords;

plan tests => 2;

my $def = sub { { name => "Cxtest", frets => [ -1, 3, 2, 0, 1, 0 ] } };

is( ChordPro::Chords::add_config_chord( $def->() ), undef, "Add chord" );
ChordPro::Chords::add_config_chord( $def->() );

my @found = grep { $_ eq "Cxtest" } @{ ChordPro::Chords::chordnames() };
is( scalar(@found), 1, "Redefined chord listed once" );
