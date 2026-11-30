function write_problem_tables(results, tables_dir)
% WRITE_PROBLEM_TABLES One LaTeX table per problem, one column per variant
%
% Writes tables_dir/taillard_<i>.tex with the problem's bounds and, for
% every variant, best, mean, median, std, RPD best/mean and mean error to
% the lower bound over its runs.
%
% Args:
%   results    - Struct array from run_experiment()
%   tables_dir - Existing directory for the .tex files

    num_variants = length(results(1).variants);
    col_spec = ['|l|', repmat('r|', 1, num_variants)];

    for i = 1:length(results)
        tex_file = fullfile(tables_dir, sprintf('taillard_%d.tex', i));
        fid = fopen(tex_file, 'w');
        if fid == -1
            error('generate_report:openFailed', 'Cannot open %s for writing', tex_file);
        end
        cleanup = onCleanup(@() fclose(fid));

        [prob_M, prob_N] = size(results(i).P);
        ub = results(i).ub;
        rows = {'Best Found', 'Mean', 'Median', 'Std Dev', ...
                'RPD Best (\%)', 'RPD Mean (\%)', 'Mean Error (LB)'};
        fmts = {'%.0f', '%.1f', '%.1f', '%.1f', '%.2f', '%.2f', '%.1f'};
        vals = zeros(numel(rows), num_variants);
        for v = 1:num_variants
            fv = results(i).variants(v).stats.vals(:, end);
            vals(:, v) = [min(fv); mean(fv); median(fv); std(fv); ...
                100 * (min(fv) - ub) / ub; 100 * (mean(fv) - ub) / ub; ...
                mean(results(i).variants(v).stats.errlb)];
        end

        fprintf(fid, '\\begin{table}[h]\n');
        fprintf(fid, '\\centering\n');
        fprintf(fid, '\\begin{tabular}{%s}\n', col_spec);
        fprintf(fid, '\\hline\n');
        fprintf(fid, '\\multicolumn{%d}{|c|}{Taillard Flowshop (%dx%d) Problem %d} \\\\ \\hline\n', ...
            num_variants + 1, prob_N, prob_M, i);
        fprintf(fid, 'Lower Bound (LB) & \\multicolumn{%d}{r|}{%d} \\\\ \\hline\n', ...
            num_variants, results(i).lb);
        fprintf(fid, 'Upper Bound (UB) & \\multicolumn{%d}{r|}{%d} \\\\ \\hline\n', ...
            num_variants, ub);
        fprintf(fid, 'Variant');
        for v = 1:num_variants
            fprintf(fid, ' & %s', results(i).variants(v).name);
        end
        fprintf(fid, ' \\\\ \\hline\n');
        for r = 1:numel(rows)
            fprintf(fid, '%s', rows{r});
            for v = 1:num_variants
                fprintf(fid, [' & ' fmts{r}], vals(r, v));
            end
            fprintf(fid, ' \\\\ \\hline\n');
        end
        fprintf(fid, '\\end{tabular}\n');
        fprintf(fid, '\\end{table}\n');
        clear cleanup;
    end
end
