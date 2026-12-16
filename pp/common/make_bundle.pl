#! perl

# Generate PDF_API2 Bundle.

# Author          : Johan Vromans
# Last Modified By: Johan Vromans
# Created         : Tue Dec 15 09:15:55 2026
# Last Modified On: Tue Dec 15 20:12:27 2026
# Update Count    : 30
# Status          : Unknown, Use with caution!

################ Common stuff ################

use strict;
use warnings;

# Package name.
my $my_package = 'ChordPro';
# Program name and version.
my ($my_name, $my_version) = qw( pdfap_bundle.pl 0.01 );

################ Command line parameters ################

use Getopt::Long 2.13;

# Command line options.
my $output;
my $verbose = 1;		# verbose processing

# Development options (not shown with -help).
my $debug = 0;			# debugging
my $trace = 0;			# trace (show process)
my $test = 0;			# test mode.

# Process command line options.
app_options();

# Post-processing.
$trace |= ($debug || $test);

# Output redirection, if requested.
if ( $output && $output ne "-" ) {
    close(STDOUT);
    open( STDOUT, '>:utf8', $output )
      or die("$output: $!\n");
}

################ The Process ################

@ARGV = qw( ChordPro PDF::API2 Font::TTF Text::Layout SVGPDF )
  unless @ARGV;

use Cwd;
use File::Find;

use lib '../../CPAN';
use lib '../../lib';
use lib '../../lib/ChordPro/lib';

my @files;
for my $package ( @ARGV ) {
    my $here = cwd;
    eval "use $package;"; die($@) if $@;
    my $prefix = $package =~ s;::;/;gr ;
    @files = ( $package );
    my $base = $INC{"$prefix.pm"};
    die("$prefix.pm") unless $base;
    $base =~ s/\Q$prefix\E\.pm$//;
    chdir($base) || die("$base: $!\n");
    find( { wanted => \&wanted, no_chdir => 1 }, "$prefix" );
    print map { "use $_;\n" } sort @files;
    chdir($here);
}

sub wanted {
    return unless /^(.+)\.pm$/;
    return if m;/lib/;;
    my $mod = $1;
    $mod =~ s;/;::;g;
    push( @files, $mod );
}


################ Subroutines ################

sub app_options {
    my $help = 0;		# handled locally
    my $ident = 0;		# handled locally

    # Process options, if any.
    # Make sure defaults are set before returning!
    return unless @ARGV > 0;

    if ( !GetOptions(
		     'output=s' => \$output,
		     'ident'	=> \$ident,
		     'verbose+'	=> \$verbose,
		     'quiet'	=> sub { $verbose = 0 },
		     'trace'	=> \$trace,
		     'help|?'	=> \$help,
		     'debug'	=> \$debug,
		    ) or $help )
    {
	app_usage(2);
    }
    app_ident() if $ident;
}

sub app_ident {
    print STDERR ("This is $my_package [$my_name $my_version]\n");
}

sub app_usage {
    my ($exit) = @_;
    app_ident();
    print STDERR <<EndOfUsage;
Usage: $0 [options]
   --output=XXX		output file
   --ident		shows identification
   --help		shows a brief help message and exits
   --verbose		provides more verbose information
   --quiet		runs as silently as possible

Supported platforms:
    Fedora 42, Rawhide
    Ubuntu 22.04 LTS, perl 5.34.0, custom wxWidgets 3.2.4
    Ubuntu 24.04 LTS, perl 5.38.2, wxWidgets 3.2.4
    Microsoft Windows 10, Strawberry perl, wxWidgets 3.x
    macOS Catalina, Homebrew Perl 5.34, Homebrew wxWidgets 3.2.2
EndOfUsage
    exit $exit if defined $exit && $exit != 0;
}
