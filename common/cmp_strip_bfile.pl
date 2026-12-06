#!perl

# Compare an extract from stripped with the corresponding (synthesized) b-files,
# and (re-)synthesize if the latter is different or missing
# @(#) $Id$
# 2026-10-29: Georg Fischer: copied from ../common/extract_info.pl
#
#:# usage:
#:#   perl cmp_strip_bfile.pl [-d debug] [-f bfdir] input.seq4
#:#       -d level    debug level none(0), some(1), more(2)
#:#       -f bfdir    diretory where to store/update the b-files
#---------------------------------
use strict;
use integer;
my ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday) = gmtime (time);
my $utc_stamp = sprintf ("%04d-%02d-%02dT%02d:%02d:%02d\z"
        , $year + 1900, $mon + 1, $mday, $hour, $min, $sec);
my $GITS =  $ENV{'GITS'};
my $system = ($ARGV[0] =~ "win") ? "win" : "bash";
my $READ_LEN_MAX = 100000000; # 100 MB
my $srcdir = "$GITS/OEIS-mat/common/bfile";
my $debug  =  0; # 0 (none), 1 (some), 2 (more)
my $tardir = $srcdir; # target directory
if (scalar(@ARGV) == 0) {
    print `grep -E "^#:#" $0 | cut -b3-`;
    exit;
}
while (scalar(@ARGV) > 0 and ($ARGV[0] =~ m{\A\-})) {
    my $opt = shift(@ARGV);
    if (0) {
    } elsif ($opt =~ m{\-d}) {
        $debug    = shift(@ARGV);
    } elsif ($opt =~ m{\-o}) {
        $tardir   = shift(@ARGV);
    } else {
        die "invalid option \"$opt\"\n";
    }
} # while ARGV

my $access = "1971-01-01 00:00:00"; # modification timestamp from the file
my $aseqno;
my $bfimax  = 0;
my $bfimin  = "";
my $srcname;
my $tarname;
my $buffer; # contains the whole file
my $datalist;
my $filesize  = 0; # file size in bytes from the operating system
my $line;
my $nok = 0; # no errors so far
my $offset1;
my $seqno;
my $termno;
my @terms   = ();

while (<>) {
    s/\s+\Z//; # chompr
    $line = $_;
    #                     1   1
    if ($line =~ m{\A[A-Z](\d+)\t}) {
        $seqno = $1;
        $srcname = "$srcdir/b$seqno.txt";
        $tarname = "$tardir/b$seqno.txt";
        # s.aseqno, s.offset1, a.termno, a.data FROM seq4 s, asdata a
        ($aseqno, $offset1, $termno, $datalist) = split(/\t/, $line);
        $datalist =~ s{\s}{}g;
        if (&read_file($srcname) == 0) { # -> $buffer
            &synthesize("b-file did not exist") ;
        } else { # was readable
            &extract_bfile(); # -> $terms, $bfimin, $bfimax
            my $termlist = join(",", @terms);
            if (0) {
            } elsif (scalar(@terms) == 0) { # empty -> synthesize it
                &synthesize("b-file was empty");
            } elsif ($offset1 != $bfimin) {
                &synthesize("b-file had wrong bfimin $bfimin != asinfo.offset1 $offset1 ");
            } elsif ($termlist ne $datalist) { # datalist differs -> synthesize it
                &synthesize("b-file differs from stripped data"
                    . "\n#   " . sprintf("%6d", scalar(@terms)) . " termlist=" . (length($termlist) < 100 ? $termlist : substr($termlist, 0, 64) . "..." . substr($termlist, -32))
                    . "\n#   " . sprintf("%6d", $termno)        . " datalist=" . (length($datalist) < 100 ? $datalist : substr($datalist, 0, 64) . "..." . substr($datalist, -32)));
            } else { 
                # existing b-file is ok
            }
        } # was readable
    } else {
      # ignore lines without aseqno
    }
} # while <> 
print STDERR "# cmp_strip_bfile: " . ($nok == 0 ? "no problems" : "$nok problems") . "\n";
#--------
sub synthesize {
    my ($message) = @_;
    $nok ++;
    print STDERR "# $aseqno $message\n";
    open(TAR, ">", $tarname) || die "cannot write $tarname";
    print TAR "# A$seqno (b-file synthesized from seq cmp_strip.)\n";
    my $index = $offset1;
    my @datas = split(/\,/, $datalist);
    foreach my $data (@datas) {
        print TAR "$index $data\n";
        $index ++;
    } # foreach $line
    print TAR "\n\n"; # for APH
    close(TAR);
    print STDERR "# A$seqno: $tarname synthesized\n";
} # synthesize
#--------
sub read_file { # return length read; write global $access, $buffer, $filesize
    my ($filename) = @_;
    if ($debug > 0) {
        print STDERR "# read_file \"$filename\"\n";
    }
    if (open(SRC, "<", $filename)) {
        my ($dev, $ino, $mode, $nlink, $uid, $gid, $rdev, $size, $atime
            , $mtime, $ctime, $blksize, $blocks) = stat(SRC);
    #   ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday) = gmtime ($mtime);
    #   $access = sprintf ("%04d-%02d-%02d %02d:%02d:%02d"
    #       , $year + 1900, $mon + 1, $mday, $hour, $min, $sec); # in UTC: "2019-01-23 08:07:00"
        read(SRC, $buffer, $READ_LEN_MAX); # 100 MB, should be less than 10 MB
        $filesize = $size;
        close(SRC);
    } else {
        $buffer = "";
    }
    return length($buffer);
} # read_file
#--------
sub extract_bfile {
    @terms = ();
    $bfimin = "";
    $bfimax = "";
    foreach my $line (split(/\n/, $buffer)) {
        $line =~ s{\#.*}{};  # remove comment
        $line =~ s{\s+\Z}{}; # remove trailing whitespace
        if (length($line) == 0) {
            # ignore empty line
        #                        1      1   2      2
        } elsif ($line =~ m{\A\s*(\-?\d+)\s+(\-?\d+)}) { # index space term in loose format
            my ($index, $term) = ($1, $2);
            if (length($bfimin) == 0) { # first record
                $bfimin = $index;
            }
            $bfimax = $index;
            push(@terms, $term);
            # loose
        } else {
            # ? wrong format - ignore
        }
    } # foreach $line
} # extract_bfile
#--------
__DATA__
# A300045 (b-file synthesized from seq bfsynth.pl)
0 1
1 1
2 2
3 12
4 312
5 37008
6 18540576
7 37740977856
8 308640640553856