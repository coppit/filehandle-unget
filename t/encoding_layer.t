use strict;
use FileHandle;
use FileHandle::Unget;
use Test::More tests => 1;
use File::Temp;

my $tmp = File::Temp->new();
binmode $tmp;
print $tmp "h\xc3\xa9llo w\xc3\xb6rld\nsecond \xe2\x82\xac line\n";
close $tmp;

# With a decoding layer, reads must return characters and tell() must count bytes, as for a plain FileHandle
sub read_with
{
  my $class = shift;

  my $fh = $class->new($tmp->filename);
  binmode $fh, ':encoding(UTF-8)';

  my @results;

  push @results, getc $fh, getc $fh, tell $fh;

  $fh->ungetc(ord $results[1]);
  push @results, tell $fh, scalar <$fh>, tell $fh;

  my $buffer;
  push @results, read($fh, $buffer, 9), $buffer, tell $fh;

  $fh->ungetc(0x20AC);
  push @results, getc $fh, scalar <$fh>;

  $fh->close;

  return \@results;
}

# 1
is_deeply(read_with('FileHandle::Unget'), read_with('FileHandle'), 'Same results as FileHandle with :encoding(UTF-8)');
