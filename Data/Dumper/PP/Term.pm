package Data::Dumper::PP::Term;

=head1 NAME

Data::Dumper::PP::Term - interrogate state and capabilities of controlling terminal

=head1 DESCRIPTION

C<Data::Dumper::PP::Term> provides a handful of utility functions for querying the
dimensions and display capabilities of the controlling terminal. It is chiefly used
by the C<Data::Dumper::PP::Highlight> module.

=cut

use strict;
use warnings;

require Exporter;
our $VERSION = '1.0';
our @ISA     = qw(Exporter);
our @EXPORT  = qw(dumb_term get_cols set_tabs);


=head2 dumb_term

Ascertain whether the controlling device appears to be a "dumb"
terminal (i.e., one without an addressable cursor or support for
ECMA-48 escape sequences).

This function works by first inspecting the C<TERM> environment
variable and comparing it case-insensitively to the string C<"dumb">.
If no such variable is defined in the environment, C<tput hc> is
consulted instead.

Returns either 1 (true) or 0 (false).

=cut

sub dumb_term {
	return 1 if defined($ENV{TERM}) && lc($ENV{TERM}) eq "dumb";
	return 1 if 0 == `tput hc >/dev/null 2>&1; printf $?`;
	return 0;
}


=head2 get_cols

Retrieve the width of the controlling terminal in text columns.

This function first checks the environment variable C<COLUMNS>,
which is ordinarily set by the shell automatically. In the event
that no such variable is defined in the environment, C<tput cols>
and C<stty size> are consulted (in that order).

As a failsafe, the function returns a value of 80 if the previous
methods fail to return a meaningful value.

=cut

sub get_cols {
	my $cols;
	if(defined($ENV{COLUMNS})){
		$cols = int $ENV{COLUMNS};
		return $cols if $cols > 0;
	}
	if($cols = `tput cols 2>/dev/null`){
		chomp($cols);
		$cols = int $cols;
		return $cols if $cols > 0;
	}
	if($cols = `stty size 2>/dev/null`){
		chomp($cols);
		my @size = split " ", $size;
		$cols = int $size[1];
		return $cols if $cols > 0;
	}
	return 80;
}


=head2 set_tabs $size

Return a string containing ANSI escape sequences to set the terminal's tabstops.

If the controlling terminal appears to be a dumb terminal (as reported by L<dumb_term>),
the empty string is returned. Otherwise, a list of tabstops bookended by carriage returns
is produced; this process calls L<get_cols> to determine how many tabstops are needed to
fill the terminal window.

The output is identical to that produced by C< tabs -I<N> >.

=cut

sub set_tabs {
	return "" if dumb_term;
	my $size = shift;
	my $cols = get_cols;
	my $pad  = " " x $size;
	my $tabs = "\eH$pad" x (int($cols / $size) + 1);
	return "\r\e[3g$tabs\eH\r";
}

1;
