package Data::Dumper::PP;

=head1 NAME

Data::Dumper::PP - pretty-printer for L<Data::Dumper> output

=head1 SYNOPSIS

	use Data::Dumper::PP;
	
	# Write pretty-printed hash to STDOUT
	pp \%hash;
	
	# As above, but with syntax highlighting included
	pp \%hash, {highlight => 1};

=head1 DESCRIPTION

This module exports a function named C<pp> that calls L<Data::Dumper>
on its argument, modifies the returned string, then prints it to STDOUT.

=cut

use strict;
use warnings;
use Data::Dumper::PP::Highlight;

require Exporter;
our $VERSION = '1.0';
our @ISA     = qw(Exporter);
our @EXPORT  = qw(pp);

use Data::Dumper;
$Data::Dumper::Useqq = 1;
$Data::Dumper::Indent = 1;
$Data::Dumper::Sortkeys = 1;
$Data::Dumper::Trailingcomma = 1;


=head2 pp $ref [, %options]

Pretty-print the output of L<Data::Dumper>, replacing the 2-space indentation
style used when L<$Data::Dumper::Indent> is set to C<1> with actual tabs, and
unwrapping the outer C<$VAR1 = {…}> block.

=cut

sub pp {
	my $ref = shift;
	my %opts = (highlight => 1, unwrap => 1, print => 1);
	if($#_ >= 0){
		my $add_opts = shift;
		my ($key, $value);
		while(($key, $value) = each %$add_opts){
			$opts{$key} = $value;
		}
	}
	my $dump = Dumper($ref);
	$dump =~ s/^(?:  )+/"\t"x(length($&)\/2)/gme;
	
	if($opts{unwrap}){
		$dump =~ s/\A\$VAR\d+ = \{\R|,\R\};\R?\z//g;
		$dump =~ s/^\t//gm;
	}
	$dump =~ s/\R+$//;
	$dump .= "\n";
	
	$dump = highlight($dump) if $opts{highlight};
	print $dump if $opts{print};
	return $dump;
}

1;

=head1 SEE ALSO

L<Data::Dumper::PP::Highlight>, L<Data::Dumper>.

=head1 AUTHOR

Copyright E<copy> 2026, John Gardner E<lt>gardnerZ<>johnZ<>gZ<>@Z<>gmailZ<>.Z<>comE<gt>.
Freely released under the L<http://opensource.org/licenses/ISC|ISC license>.

=cut
