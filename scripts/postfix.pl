#!perl

# Create a postfix (RPN) string from an expression with parentheses.
# @(#) $Id$
# 2026-11-26, Georg Fischer: copied from joeis-lite/internal/fischer/post_infix.pl; *BK=74
#
#:# Usage:
#:#   perl postfix.pl [-d debug] [-p patternfile] infile > outfile
#--------------------------------------------------------
use strict;
use integer;
use warnings;
my ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst) = localtime (time);
my $timestamp = sprintf ("%04d-%02d-%02d %02d:%02d:%02d", $year + 1900, $mon + 1, $mday, $hour, $min, $sec);
$timestamp = sprintf ("%04d-%02d-%02d", $year + 1900, $mon + 1, $mday);

my $debug = 0;
if (scalar(@ARGV) == 0) {
    print `grep -E "^#:#" $0 | cut -b3-`;
    exit;
}
my $sep        = ",";  # separator for postfix strings
while (scalar(@ARGV) > 0 and ($ARGV[0] =~ m{\A[\-\+]})) {
    my $opt = shift(@ARGV);
    if (0) {
    } elsif ($opt  =~ m{d}) {
        $debug     = shift(@ARGV);
    } elsif ($opt  =~ m{p}) {
    } else {
        die "invalid option \"$opt\"\n";
    }
} # while $opt

my %opers =
  ( "x" ,  5
  , "u" ,  4
  , "-" ,  5
  , "(" , 10
  , ")" , 10
  );
my $line = shift(@ARGV);
# while (<>) {
#     s{\s+\Z}{}; # chompr
#     $line .= $_;
# } # while <>
my @input = split(//, $line);
my $output = "";
my $prio;
my @stack = ();
my $top = -1;
foreach my $ch (@input) {
    if ($ch eq " ") { # ignore spaces
    } elsif ($ch =~ m{[A-S]}) { # copy operands to output
        $output .= "$sep$ch";
    } elsif ($ch eq "(") { # push "("
        push(@stack, $ch); $top ++;
    } elsif ($ch eq ")") { # ")" - pop down to "("
        my $elem = pop(@stack); $top --;
        my $busy = 1;
        while($busy == 1 && $elem ne '(') {
            $output .= "$sep$elem";
            if ($top >= 0) {
                $elem = pop(@stack); $top --;
            } else {
                $busy = 0;
            }
        } # while
        if ($top < 0) {
            print "stack underflow\n";
            last;
        }
        # now $elem = "(" - throw it off
    } else { # should be an operator
        $prio = $opers{$ch};
        if (defined($prio)) { # known operator
            while ($top >= 0 && $opers{$stack[$top]} >= $prio) {
                my $elem = pop(@stack); $top --;
                $output .= $sep . $elem;
            } # while 
            push(@stack, $ch); $top ++;
        } else {
            print "wrong operator \"$ch\"\n";
            last;
        }
    }
    if ($debug >= 1) {
        print "# stack[$top]: " . join(" ", @stack) . "\n";
    }
} # foreach
while ($top >= 0) {
    $output .= $sep . $stack[$top --];
}
print "$output\n";
__DATA__
