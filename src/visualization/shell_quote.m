function q = shell_quote(s)
% SHELL_QUOTE Quote a string as one literal POSIX shell word
%
%   q = shell_quote(s) wraps s in single quotes, writing each embedded
%   single quote as '\''. Inside single quotes the shell expands nothing,
%   so ; # $ ` spaces and the rest reach the command as plain text.
%   Accepts a char row or a cell array of them (returns a cell array).

    if iscell(s)
        q = cellfun(@shell_quote, s, 'UniformOutput', false);
        return;
    end
    q = ['''' strrep(s, '''', '''\''''') ''''];
end
