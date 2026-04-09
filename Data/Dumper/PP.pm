package Data::Dumper::PP;

=encoding utf8

=head1 NAME

C<Data::Dumper::PP> – pretty-printer for L<Data::Dumper> output

=head1 SYNOPSIS

	use Data::Dumper::PP;

	# Write pretty-printed hash to STDOUT
	pp \%hash;

	# As above, but with syntax highlighting disabled
	pp \%hash, {highlight => 0};

=head1 DESCRIPTION

This module exports a function named L<pp()|/pp($ref [, $options])> that
calls L<Data::Dumper> on its argument, modifies the returned string, and
optionally prints it to STDOUT before returning the final result.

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


=head2 Functions

=over 4

=item B<pp>(I<$ref> I<[, $options]>)

Pretty-print the output of L<Data::Dumper>, replacing the 2-space indentation
style used when L<$Data::Dumper::Indent|Data::Dumper> is set to C<1> with actual
tabs, and unwrapping the outer C<$VAR1 = {…}> block.

A hash reference may be passed as a secondary argument to refine the behaviour
of the pretty-printing procedure. See the L<options list|/Options> below.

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
		$dump =~ s/\A\$VAR\d+ = (\{\}|\[\]);?$/$1/g;
		$dump =~ s/^\t//gm;
	}
	$dump =~ s/\R+$//;
	$dump .= "\n";
	
	$dump = highlight($dump) if $opts{highlight};
	print $dump if $opts{print};
	return $dump;
}

1;

__END__

=back

=head2 Options

The following options (and their defaults) are as follows:

=over 4

=item C<highlight> (default: C<1>)

Whether syntax highlighting is enabled or not. Enabling this option doesn't
guarantee that output I<will> be highlighted, as other factors like redirection
and environment variables can influence whether highlighting is applied to the
final result.

Refer to the L<should_highlight()|Data::Dumper::PP::Highlight/"should_highlight()">
function for details on how highlighting support is determined if enabled.

=item B<C<print>> (default: C<1>)

Whether the pretty-printed result should be written to STDOUT before returning.

=item C<unwrap> (default: C<1>)

Strip the enclosing C<$VAR1 = …> wrapper added by L<Data::Dumper>. Output is
dedented by one level, and the trailing comma of the last item is stripped.

=back

=head1 SEE ALSO

L<Data::Dumper::PP::Highlight>,
L<Data::Dumper::PP::Term>,
L<Data::Dumper>.

=head1 AUTHOR

Copyright E<copy> 2026, John Gardner E<lt>gardnerZ<>johnZ<>gZ<>@Z<>gmailZ<>.Z<>comE<gt>.
Freely released under the L<ISC license|https://opensource.org/licenses/ISC>.
