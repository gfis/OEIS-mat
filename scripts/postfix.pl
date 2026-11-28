#!perl

# Create a postfix (RPN) string from an expression with parentheses.
# @(#) $Id$
# 2026-11-26, Georg Fischer: copied from joeis-lite/internal/fischer/post_infix.pl; *BK=74
#
#:# Usage:
#:#   perl postfix.pl [-d debug] [-p patternfile] infile > outfile
#
# Cf. https://en.wikipedia.org/wiki/Shunting_yard_algorithm#The_algorithm_in_detail 
# test with 
#   perl postfix.pl A*sin(agm(x,y))+2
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

my %prios = ("(", 2906
  , "^" ,  6
  , "*" ,  5
  , "x" ,  5
  , "/" ,  5
  , "u" ,  4
  , "+" ,  4
  , "-" ,  4
  , "<" ,  3
  , ">" ,  3
  );

my $line = "";
if (scalar(@ARGV) > 0) { # concatenated trailing commandline arguments
    $line .= join("", @ARGV);
} else { # from STDIN
    while (<>) {
        s{\s+}{}g; # chompr
        $line .= $_;
    } # while <>
} # from STDIN
$line =~ s/ //g;
my @parts = split(/(\w+)/, $line);
my @tokens;
foreach my $part (@parts) {
    if ($part =~ m{\w}) {
        push(@tokens, $part);
    } else {
        push(@tokens, split(//, $part));
    }
}
if ($debug >= 1) {
    print join(";", @tokens) . "\n";
}
my @output = &parse(@tokens);
print join(",", @output) . "\n";
#----
sub parse {
    my @tokens = @_;
    my @result = ();
    my @stack = ();
    my %functions = (); # map name -> number of arguments (later; now 1)
    my $top = -1;
    for (my $it = 0; $it < scalar(@tokens); $it ++) {
        my $token = $tokens[$it];
        if ($token eq " ") { # ignore spaces
        } elsif ($token =~ m{\A\w+\Z}) { # append names and numbers to the result
            if ($it < scalar(@tokens) - 1 && $tokens[$it + 1] eq "(") { # function name, before "("
                push(@stack, $token); $top ++;
                $functions{$token} = 1;
            } else { # variable name or number
                push(@result, $token);
            }
        } elsif ($token eq ",") { # pop until "(" or stack empty
            while (scalar(@stack) > 0 && $stack[$top] ne "(") {
                my $op1 = pop(@stack); $top --;
                push(@result, $op1);
            }
        } elsif ($token eq "(") { # push "("
            push(@stack, $token); $top ++;
        } elsif ($token eq ")") { # ")" - pop down to "("
            while (scalar(@stack) > 0 && $stack[$top] ne "(") {
                my $op1 = pop(@stack); $top --;
                push(@result, $op1);
            }
            if ($top >= 0 && $stack[$top] eq "(") {
                pop(@stack); $top --;
                if ($top >= 0 && defined($functions{$stack[$top]})) { # is a function name
                    my $op2 = pop(@stack); $top --;
                    push(@result, $op2);
                }
            } else {
                print "missing corresponding \"(\"\n";
                last;
            }
        } else { # should be an operator
            my $op1 = $token;
            if (defined($prios{$op1})) { # known operator
                my $prio1 = $prios{$op1};
                while ($top >= 0 && $stack[$top] ne "(" && $prios{$stack[$top]} > $prio1) {
                    my $op2 = pop(@stack); $top --;
                    push(@result, $op2);
                } # while
                push(@stack, $op1); $top ++;
            } else {
                print "wrong operator \"$token\"\n";
                last;
            }
        }
        if ($debug >= 1) {
            print "# stack[0..$top]: " . join(" ", @stack) . ", result: " . join(",", @result) . "\n";
        }
    } # for $it
    while ($top >= 0) {
        push(@result, $stack[$top --]);
    }
    return @result;
} # sub parse
__DATA__

