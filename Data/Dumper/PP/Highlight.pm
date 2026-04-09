package Data::Dumper::PP::Highlight;

=encoding utf8

=head1 NAME

C<Data::Dumper::PP::Highlight> – syntax highlighting for L<Data::Dumper> output

=head1 SYNOPSIS

	use Data::Dumper::PP::Highlight;

	# Highlight scalar values
	my $str = highlight("Colourful string\\n");
	my $int = highlight(40);
	my $und = highlight(undef);

	# Print SGR-encoded strings to stdout
	printf "String: %s\nInteger: %s\nUndefined: %s\n", $str, $int, $und;

=head1 DESCRIPTION

This module contains subroutines and escape code definitions for styling the output
of L<Data::Dumper>. Users should enable highlighting via the L<Data::Dumper::PP> module.

=cut

use strict;
use warnings;
use Data::Dumper::PP::Term;

require Exporter;
our $VERSION   = '1.0';
our @ISA       = qw(Exporter);
our @EXPORT    = qw(highlight should_highlight);
our @EXPORT_OK = qw(escstr);


# Token styles
our $str    = "\e[38;5;14m";  # Quoted string literals
our $esc    = "\e[35m";       # Escape sequences within quoted strings
our $num    = "\e[38;5;13m";  # Numeric literals
our $op     = "\e[38;5;9m";   # Operators such as “=>”
our $undef  = "\e[38;5;8m";   # Undefined value
our $var    = "\e[38;5;76m";  # Pseudo-variable labels such as "$VAR1"

# Style effects
our $fade   = "\e[2m";        # Enable dimmed text
our $unFade = "\e[22m";       # Disable dimmed text
our $reset  = "\e[39m";       # Set foreground colour to default


=head2 Functions

All functions are exported by default.

=over 4

=item B<escstr>(I<$input>[, I<$no_interpolate>])

Highlight escape sequences inside a quoted string literal.

When I<C<$no_interpolate>> is passed a truthy value, only single-quotes and backslashes
are escaped, as per the interpolation rules of single-quoted strings.

This function is called internally by L<highlight()|/highlight($input)> when evaluating
the replacement string for a matched string literal.

=cut

sub escstr {
	my $input = shift;
	if(shift){
		$input =~ s/\\(?:\\|')/$esc$&$str/g;
		return $input;
	}
	$input =~ s/\\
		(?: \\ | "                           # Backslash or double-quote
		| [abefnrt]                          # Fixed characters
		| [0-7]{3}                           # Octal codepoint (3-digit)
		| o \{ [0-7]+ \}                     # Octal codepoint (variable-length)
		| x [0-9A-Fa-f]{2}                   # Hex codepoint (2-digit)
		| x \{ [0-9A-Fa-f]+ \}               # Hex codepoint (variable-lenth)
		| N \{ (?:U\+[0-9A-Fa-f]+|[^}]+) \}  # Named or numbered character
		| c (?:[\@A-Za-z\[\]^_?]|\\)         # Control-…
		)
	/$esc$&$str/gx;
	return $input;
}


=item B<highlight>(I<$input>)

Insert ANSI escape sequences to highlight the output of L<Data::Dumper>.

Returns a copy of the original string embedded with terminal formatting codes.

=cut

sub highlight {
	my $quote = "$fade\"$unFade";
	my $apost = "$fade'$unFade";
	my $input = shift;
	$input =~ s/
		(?:^\t*|\x20) \K
		" ((?:[^"\\]|\\.)*+) "
	/$str.$quote.escstr($1).$quote.$reset/gmex;
	$input =~ s/
		(?:^\t*|\x20) \K
		' ((?:[^'\\]|\\.)*+) '
	/$str.$apost.escstr($1,1).$apost.$reset/gmex;
	$input =~ s/ \K=>(?= )/$op=>$reset/g;
	$input =~ s/ \Kundef(?=,?$)/$undef$&$reset/gm;
	$input =~ s/ \K(-?\d+)(?=,?$)/$num$1$reset/gm;
	$input =~ s/(?:,|\{\}?|\[\]?)$|(?:\{?\}|\[?\])[,;]?$/$fade$&$unFade/gm;
	$input =~ s/^\$(VAR\d+) +(=)(?=$|\s)/${var}$fade\$${unFade}$1 $op=$reset/g;
	return set_tabs(4) . "$input" . set_tabs(8);
}


=item B<should_highlight>()

Check whether it's safe to use ANSI escape sequences, based on whether
STDOUT is attached to a terminal-like device (as informed by L<isatty(3)>).

Additionally, the C<L<$NO_COLOR|https://no-color.org/>> and C<$FORCE_COLOR>
environment variables are interrogated firsthand if defined. The latter takes
precedence over the former if both are present in the environment. C<$FORCE_COLOR>
may be set to C<1>, C<2>, C<3>, C<true>, or the empty string; assigning any other
value will cause colours to be disabled, as per L<node(1)>.

Non-US spellings (C<$NO_COLOUR>, C<$FORCE_COLOUR>) are supported as a fallback
if their American counterparts are undefined in the environment.

=cut

sub should_highlight {
	my $force =
		defined($ENV{FORCE_COLOR})  ? $ENV{FORCE_COLOR}  :
		defined($ENV{FORCE_COLOUR}) ? $ENV{FORCE_COLOUR} :
		undef;
	if(defined($force)){
		return 1 if $force =~ m/^(?:[1-3]|true)?$/;
		return 0;
	}
	my $disable =
		defined($ENV{NO_COLOR})  ? $ENV{NO_COLOR}  :
		defined($ENV{NO_COLOUR}) ? $ENV{NO_COLOUR} :
		undef;
	return 1 if defined($disable);
	return -t 1;
}

1;

__END__

=back

=head1 SEE ALSO

L<Data::Dumper::PP>,
L<Data::Dumper::PP::Term>,
L<Data::Dumper>.

=head1 AUTHOR

Copyright E<copy> 2026, John Gardner E<lt>gardnerZ<>johnZ<>gZ<>@Z<>gmailZ<>.Z<>comE<gt>.
Freely released under the L<ISC license|https://opensource.org/licenses/ISC>.
