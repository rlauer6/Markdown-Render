use strict;
use warnings;

use Test::More;
use File::Temp qw(tempfile);
use Pod::Markdown;
use Markdown::Render;

my $pod = <<'END_OF_POD';
=head1 What Belongs in F<project.mk>

See L</What Belongs in F<project.mk>>.

=head2 DARKPAN_REQUIRES

See L</DARKPAN_REQUIRES>.

=cut
END_OF_POD

my ( $fh, $filename ) = tempfile( UNLINK => 1 );
print {$fh} $pod;
close $fh;

my $markdown = Markdown::Render->pod_to_markdown($filename);

like( $markdown, qr/\(\#what-belongs-in-projectmk\)/xsm, 'POD link removes period' );
like( $markdown, qr/\(\#darkpan_requires\)/xsm, 'POD link preserves underscore' );

my $md = Markdown::Render->new( markdown => $markdown );
my $toc = $md->create_toc;

like( $toc, qr/\(\#what-belongs-in-projectmk\)/xsm, 'matching TOC link' );
like( $toc, qr/\(\#darkpan_requires\)/xsm, 'matching TOC underscore link' );

open my $input, '<', $filename or die "could not open $filename: $!";
is( Markdown::Render->pod_to_markdown($input), $markdown, 'accepts a filehandle' );
close $input;

done_testing;

1;
