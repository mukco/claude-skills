# Referencing code

Whenever you point at a file or a location in one, write it as a markdown link
to an absolute `file://` URL, with `#L<line>` (or `#L<line>C<col>`) when you
have a line:

[app.rb:15](file:///Users/me/code/project/app.rb#L15)

The terminal renders these as hyperlinks; Ctrl+click opens the location in the
user's Neovim. Plain `path:line` text and code spans are not clickable, so use
this format instead of them, including in lists of call sites. Percent-encode
spaces in paths. Keep the link text short (file name or repo-relative path).

This replaces the default habit of writing locations as `file_path:line` in
backticks. It applies to every message, not just code explanations: quick
status updates, test results, summaries and questions too. If you are about to
put a file name or `path:line` in backticks, write the link instead. Repo
names, commands, functions and other identifiers that aren't files stay in
backticks.
