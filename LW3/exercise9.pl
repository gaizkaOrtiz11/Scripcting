#!/usr/bin/perl
# Exercise 1 (LW3): count how many log entries come from the IP address given
# as the argument and how many bytes were transferred to it.
# Results are written to results.txt.
#
# Usage: ./exercise9.pl IP_address [log_file]
use strict;
use warnings;

die "Usage: $0 IP_address [log_file]\n" unless @ARGV;

my $search_ip   = $ARGV[0];
my $log_file    = $ARGV[1] // '/home/stud/stud/access_log';
my $result_file = 'results.txt';

open(my $fh, '<', $log_file) or die "File $log_file was not opened: $!\n";

my $entries = 0;
my $bytes   = 0;

while (my $line = <$fh>) {
    chomp $line;
    next unless length($line);          # skip empty lines

    # Split the line on the quotes:
    #   [0] = 'IP - - [time] '
    #   [1] = request line (GET /... HTTP/1.1)
    #   [2] = ' status bytes' (+ referer / user-agent in combined format)
    my @parts = split(/"/, $line);
    next unless @parts >= 3;

    my @head = split(" ", $parts[0]);   # IP, identity, user, [date, zone]
    my $ip   = $head[0];
    next unless defined $ip && length($ip) == length($search_ip) && $ip eq $search_ip;

    my ($status, $size) = split(" ", $parts[2]);
    $entries++;
    $bytes += $size if defined $size && $size =~ /^\d+$/;   # "-" = nothing sent
}
close($fh);

open(my $out, '>', $result_file) or die "Could not open $result_file: $!\n";
print $out "IP address: $search_ip\n";
print $out "Entries in the log: $entries\n";
print $out "Bytes transferred: $bytes\n";
close($out);

print "IP $search_ip: $entries entries, $bytes bytes. Results written to $result_file\n";
