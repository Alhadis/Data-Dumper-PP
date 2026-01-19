package Data::Dumper::PP::Term;

=encoding utf8

=head1 NAME

C<Data::Dumper::PP::Term> – interrogate state and capabilities of controlling terminal

=head1 SYNOPSIS

	use Data::Dumper::PP::Term;

	# Set terminal tab-widths to something more readable
	print set_tabs(4);

	# Get terminal window's width in columns
	my $columns = get_cols;
	printf "TTY is %s columns wide\n", $columns;

	# Bleat self-deprecating remark if TERM=dumb
	print "I'm dumb\n" if dumb_term;

=head1 DESCRIPTION

C<Data::Dumper::PP::Term> provides a handful of utility functions for querying the
dimensions and display capabilities of the controlling terminal. It is chiefly used
by the L<Data::Dumper::PP::Highlight> module.

=cut

use strict;
use warnings;

require Exporter;
our $VERSION = '1.0';
our @ISA     = qw(Exporter);
our @EXPORT  = qw(dumb_term get_cols set_tabs);


=head2 Functions

All functions are exported by default.

=over 4

=item B<dumb_term>()

Ascertain whether the controlling device appears to be a "dumb"
terminal (i.e., one without an addressable cursor or support for
ECMA-48 escape sequences).

This function works by first inspecting the C<TERM> environment
variable and comparing it case-insensitively to the string C<"dumb">.
If no such variable is defined in the environment, C<tput hc> is
consulted instead.

Returns either C<1> (true) or C<0> (false).

=cut

sub dumb_term {
	return 1 if defined($ENV{TERM}) && lc($ENV{TERM}) eq "dumb";
	return 1 if 0 == `tput hc >/dev/null 2>&1; printf $?`;
	return 0;
}


=item B<get_cols>()

Retrieve the width of the controlling terminal in text columns.

This function first checks the environment variable C<COLUMNS>,
which is ordinarily set by the shell automatically. In the event
that no such variable is defined in the environment, “C<tput cols>”
and “C<stty size>” are consulted (in that order).

As a failsafe, the function returns a value of C<80> if the previous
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
		my @size = split " ", $cols;
		$cols = int $size[1];
		return $cols if $cols > 0;
	}
	return 80;
}


=item B<set_tabs>(I<$size>)

Return a string containing ANSI escape sequences to set the terminal's tabstops.

If the controlling terminal appears to be a dumb terminal (as reported by L<C<dumb_term()>|/dumb_term()>),
the empty string is returned. Otherwise, a list of tabstops bookended by carriage returns
is produced; this process calls L<C<get_cols()>|/get_cols()> to determine how many tabstops are needed to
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

__END__

=back

=head1 SEE ALSO

L<Data::Dumper::PP>,
L<Data::Dumper::PP::Highlight>,
L<Data::Dumper>.

=head1 AUTHOR

Copyright E<copy> 2026, John Gardner E<lt>gardnerZ<>johnZ<>gZ<>@Z<>gmailZ<>.Z<>comE<gt>.
Freely released under the L<ISC license|https://opensource.org/licenses/ISC>.
