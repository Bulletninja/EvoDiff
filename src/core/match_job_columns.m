function m = match_job_columns(A, B, mode)
% MATCH_JOB_COLUMNS Recover job identity between two column-permuted matrices
%
%   m = match_job_columns(A, B, mode) returns a 1xN row where m(k) is the
%   index of the column of B that holds the same job as column k of A.
%   A and B are M x N processing-time matrices whose columns are jobs.
%
%   This is the only place that recovers job identity from columns
%   (decisions/DA_identidad_de_trabajo_en_la_solucion_2026-11-28.md).
%
%   mode:
%     'assign' (default) - bijection. Identical columns are paired by
%                          occurrence order (stable sort rank), so m is
%                          always a permutation of 1:N, even with
%                          duplicate jobs. With distinct columns it equals
%                          the first-equal match.
%     'class'            - every column of A maps to the FIRST equal column
%                          of B (identical jobs share one class index).
%                          Used for frequency/entropy counts.

    if nargin < 3
        mode = 'assign';
    end
    N = size(A, 2);

    switch mode
        case 'assign'
            [~, ia] = sortrows(A');
            [~, ib] = sortrows(B');
            m = zeros(1, N);
            m(ia) = ib;
        case 'class'
            % Octave's ismember(...,'rows') returns the LAST match, so take
            % the first occurrence of each distinct column explicitly
            [U, first_idx] = unique(B', 'rows', 'first');
            [found, loc] = ismember(A', U, 'rows');
            assert(all(found), 'match_job_columns: a column of A has no equal column in B');
            m = first_idx(loc);
            m = m(:)';
        otherwise
            error('match_job_columns: unknown mode "%s"', mode);
    end
end
