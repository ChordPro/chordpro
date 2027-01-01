#! perl

# Generating a PDF must not leave the writer and its song alive once
# they are no longer in use. Long-running processes (the GUI preview)
# generate many PDFs and would otherwise grow without bound.

use strict;
use warnings;
use utf8;
use Test::More tests => 4;
use Scalar::Util qw( weaken );

use ChordPro::Testing;

use_ok "ChordPro";

BAIL_OUT("Missing out dir") unless -d "out";

my $base = "out/810_pdf_release.";
my $pdf  = $base . "pdf";
my $cho  = $base . "cho";

ok( open( my $fd, '>:utf8', $cho ), "Create $cho" );
print $fd <<EOD;
{title: Release}

[A]Hello, [Bm]World! [D]Hello, [E7]World!
EOD
close($fd);

# Record every writer, without keeping it alive.
require ChordPro::Output::PDF::Writer;
my @writers;
{
    no warnings 'redefine';
    my $new = \&ChordPro::Output::PDF::Writer::new;
    *ChordPro::Output::PDF::Writer::new = sub {
	my $w = $new->(@_);
	push( @writers, $w );
	weaken( $writers[-1] );
	return $w;
    };
}

# The PDF backend holds on to the most recent writer until the next
# run replaces it, so generate twice and check the first one.
for my $run ( 1, 2 ) {
    @ARGV = ( "--no-default-configs", "--output", $pdf, $cho );
    ::run();
}

is( scalar(@writers), 2, "Two writers created" );
ok( !defined $writers[0], "Writer of previous run released" );

unlink( $pdf, $cho );
