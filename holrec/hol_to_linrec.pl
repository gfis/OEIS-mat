#!perl
# Convert a holonomic matrix to a linear recurrence signature (reversed) if possible,
# and suppress all other records
# 2026-11-12, Georg Fischer: copied from holminti.pl
#
#:# Usage:
#:#   perl hol_to_linrec.pl [-d debug] [-1] input.seq4 > output.seq4 2>rest.seq4
#:#     MATRIX=parm1, rest ... unchanged
#:#     -d  debugging level (0=none (default), 1=some, 2=more)
#:#     -1  remove first element (constant) 
#--------------------------------------------------------
use strict;
use integer;
use warnings;

my $debug   = 0;
my $remove1 = 0;
while (scalar(@ARGV) > 0 && ($ARGV[0] =~ m{\A[\-\+]})) {
    my $opt = shift(@ARGV);
    if (0) {
    } elsif ($opt   =~ m{\-d}  ) {
        $debug      = shift(@ARGV);
    } elsif ($opt   =~ m{\-1}  ) {
        $remove1    = 1;
    } else {
        die "invalid option \"$opt\"\n";
    }
} # while $opt

my ($aseqno, $callcode, $offset, $matrix, @rest);
my $line;
while (<>) { # from $(DBAT) -x "SELECT ... FROM seq4"
# while (<DATA>) {
    my $nok = "";
    if (m{\AA\d+}) { # starts with valid aseqno
        s/\s+\Z//; # chompr
        $line = $_;
        ($aseqno, $callcode, $offset, $matrix, @rest) = split(/\t/, $line);
        if ($rest[3] =~ m{\Aholo}) {
            $matrix =~ s{\s}{}g;
            my $single = 1;
            my @list = map {
                my $elem = $_;
                $single = 0 if $elem =~ m{\,};
                $elem =~ s{[\[\]]}{}g; # remove all square brackets
                $elem
                } split(/\]\,\[/, $matrix);
            if ($debug >= 1) {
                print "# $aseqno: single=$single, " . join(",", @list) . "\n";
            }
            if ($single == 1) { 
                if ($remove1 == 1) {
                    shift(@list); # remove first from list
                }
                $matrix = "[" . join(",", @list) . "]";
                $callcode = "linearec";
                $rest[3] = "holon";
            } else {
                $nok = "not single";
            }
        } else {
            $nok = "no holo";
        }
    } else {
        $nok = "no aseqno";
    }
    if (length($nok) == 0) {
        print join("\t", $aseqno, $callcode, $offset, $matrix, @rest) . "\n";
    } else {
        print STDERR "$line\n";
    }
} # while <>
__DATA__
A369755	holose	0	[[0],[1],[3],[3],[1],[0,1]]	[1]	0	1	holon
A369756	holose	0	[[0],[1],[4],[6],[4],[1],[0,1]]	[1]	0	1	holon
A370912	holos	0	[[0],[-2,1],[5,-5],[-2,9],[5,-5]]	[0,15]	0	0	holon
A370914	holos	0	[[0],[-1],[4],[-6],[4],[-1]]	[0,45,120,231]	0	0	holon
A370349	holos	0	[[0],[-1],[3],[-3],[2],[-3],[3],[-1]]	[1,6,18,39,72,120]	0	0	holon
