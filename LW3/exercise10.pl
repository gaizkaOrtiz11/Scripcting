#!/usr/bin/perl
# Exercise 2 (LW3): extension of exercise9.pl.
#  - With an IP argument: number of entries and bytes transferred to that IP.
#  - Without an argument: list of all different IP addresses, and for each one
#    a) the number of entries, b) the bytes transferred with status code 200.
#    This is done with a hash.
# Results are printed and also written to results.txt.
#
# Usage: ./exercise10.pl [IP_address] [log_file]
use strict;
use warnings;

my $search_ip   = $ARGV[0];
$search_ip = undef if defined $search_ip && $search_ip eq '';   # "" = no IP
my $log_file    = $ARGV[1] // '/home/stud/stud/access_log';
my $result_file = 'results.txt';

open(my $fh, '<', $log_file) or die "File $log_file was not opened: $!\n";

my %entries;    # IP => number of entries
my %ok_bytes;   # IP => bytes sent with status 200
my %all_bytes;  # IP => all bytes sent (used when an IP is given)

while (my $line = <$fh>) {
    chomp $line;
    next unless length($line);

    my @parts = split(/"/, $line);
    next unless @parts >= 3;

    my ($ip) = split(" ", $parts[0]);
    next unless defined $ip;

    my ($status, $size) = split(" ", $parts[2]);
    $size = 0 unless defined $size && $size =~ /^\d+$/;     # "-" = nothing sent
    $status //= '';

    $entries{$ip}++;
    $all_bytes{$ip} += $size;
    $ok_bytes{$ip}  += ($status eq '200') ? $size : 0;
}
close($fh);

open(my $out, '>', $result_file) or die "Could not open $result_file: $!\n";

if (defined $search_ip) {
    my $count = exists $entries{$search_ip} ? $entries{$search_ip}   : 0;
    my $bytes = exists $entries{$search_ip} ? $all_bytes{$search_ip} : 0;
    my $text  = "IP address: $search_ip\n"
              . "Entries in the log: $count\n"
              . "Bytes transferred: $bytes\n";
    print $text;
    print $out $text;
}
else {
    my $header = sprintf("%-40s %10s %15s\n", "IP address", "Entries", "Bytes (200)");
    print $header;
    print $out $header;

    # most frequent IP addresses first, ties sorted by IP
    foreach my $ip (sort { $entries{$b} <=> $entries{$a} || $a cmp $b } keys %entries) {
        my $row = sprintf("%-40s %10d %15d\n", $ip, $entries{$ip}, $ok_bytes{$ip});
        print $row;
        print $out $row;
    }
    my $total = "Different IP addresses: " . scalar(keys %entries) . "\n";
    print $total;
    print $out $total;
}
close($out);
