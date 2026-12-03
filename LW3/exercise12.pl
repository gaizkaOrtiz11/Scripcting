#!/usr/bin/perl
# Exercise 4 (LW3, optional): for every directory inside the directory given as
# the first argument, add up the size of its files. Print only the directories
# whose size exceeds the size (in bytes) given as the second argument, and next
# to each one print its five largest files.
# Assumes the subdirectories contain no further directories.
#
# Usage: ./exercise12.pl directory size_in_bytes
use strict;
use warnings;

die "Usage: $0 directory size_in_bytes\n" unless @ARGV == 2;

my ($base, $limit) = @ARGV;
die "Size must be a whole number of bytes\n" unless $limit =~ /^\d+$/;
$base =~ s{/+$}{} unless $base eq '/';

opendir(my $dh, $base) or die "No such directory $base: $!\n";
my @subdirs = grep { $_ ne '.' && $_ ne '..' && -d "$base/$_" } readdir($dh);
closedir($dh);

my $found = 0;
foreach my $dir (sort @subdirs) {
    my $path = "$base/$dir";

    opendir(my $sub, $path) or do { warn "Cannot open $path: $!\n"; next };
    my %files;   # file name => size
    while (my $file = readdir($sub)) {
        next if $file eq '.' || $file eq '..';
        my $full = "$path/$file";
        next unless -f $full;
        my $size = (stat($full))[7];
        $files{$file} = $size if defined $size;
    }
    closedir($sub);

    my $total = 0;
    $total += $_ for values %files;
    next unless $total > $limit;

    $found++;
    print "$path - $total bytes\n";

    my @largest = sort { $files{$b} <=> $files{$a} || $a cmp $b } keys %files;
    splice(@largest, 5) if @largest > 5;
    foreach my $file (@largest) {
        printf("    %12d  %s\n", $files{$file}, $file);
    }
}

print "No directories in $base are larger than $limit bytes\n" unless $found;
