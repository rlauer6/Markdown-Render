use strict;
use warnings;

use Test::More;
use File::Temp qw(tempfile);
use IPC::Open3 qw(open3);
use Symbol qw(gensym);
use English qw(-no_match_vars);
use Pod::Markdown;
use Markdown::Render::CLI;

my $pod = <<'END_OF_POD';
=head1 F<project.mk>

See L</project.mk>.

=cut
END_OF_POD

my ( $fh, $filename ) = tempfile( UNLINK => 1 );
print {$fh} $pod;
close $fh;

my $cli = $INC{'Markdown/Render/CLI.pm'};

sub run_cli {
  my ( $input, @args ) = @_;

  my $error = gensym;
  my $pid = open3( my $in, my $out, $error, $EXECUTABLE_NAME,
    '-I', 'lib', '-I', 'local/lib/perl5', $cli, @args );

  print {$in} $input;
  close $in;

  local $RS = undef;
  my $output = <$out> // q{};
  my $diagnostics = <$error> // q{};
  close $out;
  close $error;
  waitpid $pid, 0;

  is( $CHILD_ERROR, 0, 'CLI exits successfully' ) or diag $diagnostics;

  return $output;
}

my $markdown = run_cli( q{}, '--pod', $filename );
like( $markdown, qr/^\# [ ] `project[.]mk`$/xsm, 'POD heading converted' );
like( $markdown, qr/\(\#projectmk\)/xsm, 'POD link normalized' );
is( run_cli( q{}, '--pod', '--infile', $filename ), $markdown, 'explicit input file' );
is( run_cli( $pod, '--pod' ), $markdown, 'POD from standard input' );

my $plain = "\@TOC\@\n\n# Example\n";
like( run_cli($plain), qr/\(\#example\)/xsm, 'ordinary Markdown still processed' );

done_testing;

1;
