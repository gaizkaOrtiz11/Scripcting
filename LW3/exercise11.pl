#!/usr/bin/perl
# Exercise 3 (LW3): print all different IP addresses whose requests got the
# response "page does not exist" (status code 404).
#
# Usage: ./exercise11.pl [log_file]
use strict;
use warnings;

my $log_file = $ARGV[0] // '/home/stud/stud/access_log';

open(my $fh, '<', $log_file) or die "File $log_file was not opened: $!\n";

my %not_found;   # IP => number of 404 responses

while (<$fh>) {
    chomp;
    s/\s+/ /g;   # merge multiple spaces into one

    my ($ip, $rfc1413, $userid, $time, $httpRequest, $statusCode, $bytes) =
        /^(\S+) (\S+) (\S+) \[([^\]]+)\] "([^"]*)" (\S+) (\S+)/;
    next unless defined $ip;   # skip lines that do not match the format

    $not_found{$ip}++ if $statusCode eq '404';
}
close($fh);

print "IP addresses that requested non-existing pages (404):\n";
foreach my $ip (sort keys %not_found) {
    printf("%-40s %6d times\n", $ip, $not_found{$ip});
}
print "Total different IP addresses: " . scalar(keys %not_found) . "\n";
