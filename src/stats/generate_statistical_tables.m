function generate_statistical_tables(results, tables_dir)
% GENERATE_STATISTICAL_TABLES Produce LaTeX tables with statistical tests
%
% Generates:
%   1. Pairwise table: exact Wilcoxon signed-rank on per-problem mean RPDs,
%      Holm-adjusted across pairs (blocked design: same problems for all)
%   2. Friedman test result with mean ranks
%   3. Comprehensive results summary with ARPD, std, best, and significance markers
%
% Args:
%   results    - Struct array from run_experiment()
%   tables_dir - Directory for output .tex files

    num_problems = length(results);
    num_variants = length(results(1).variants);

    if num_variants < 2
        return;
    end

    % Collect final RPD values per variant across all problems
    % rpd_matrix(p, v) = mean RPD for problem p, variant v
    rpd_matrix = zeros(num_problems, num_variants);
    % rpd_all{v} = vector of all final RPDs across problems and runs
    rpd_all = cell(num_variants, 1);
    for v = 1:num_variants
        rpd_all{v} = [];
    end

    for p = 1:num_problems
        for v = 1:num_variants
            fv = results(p).variants(v).stats.vals(:, end);
            rpd_runs = 100 * (fv - results(p).ub) / results(p).ub;
            rpd_matrix(p, v) = mean(rpd_runs);
            rpd_all{v} = [rpd_all{v}; rpd_runs];
        end
    end

    % Evaluations per variant: mean over runs, then over problems. Variants
    % can spend very different budgets (selective breeds only part of the
    % population per generation), so every comparison table points to it.
    mean_evals = zeros(1, num_variants);
    for v = 1:num_variants
        per_problem = zeros(num_problems, 1);
        for p = 1:num_problems
            per_problem(p) = mean(results(p).variants(v).stats.nfevals);
        end
        mean_evals(v) = mean(per_problem);
    end
    budget_note = ['Variants may use different evaluation budgets; ' ...
        'see Mean evals in the summary table.'];

    % === 1. Pairwise comparison: blocked by problem (EVODIFF-4) ===
    % Every variant runs on the same problems, so pairs are compared on
    % per-problem mean RPDs with an exact Wilcoxon signed-rank test, and
    % the p-values are Holm-adjusted across all k(k-1)/2 pairs. Pooling
    % runs across problems would test instance difficulty, not variants.
    pairs = nchoosek(1:num_variants, 2);
    m = size(pairs, 1);
    p_raw = ones(m, 1);
    n_eff = zeros(m, 1);
    wins = zeros(m, 1);
    losses = zeros(m, 1);
    for k = 1:m
        d = rpd_matrix(:, pairs(k, 1)) - rpd_matrix(:, pairs(k, 2));
        [p_raw(k), ~, n_eff(k)] = wilcoxon_signedrank(d);
        wins(k) = sum(d < 0);      % row variant has the lower (better) RPD
        losses(k) = sum(d > 0);
    end
    p_adj = holm_adjust(p_raw);
    % No adjusted p can fall below m * 2^(1-n): Holm's smallest multiplier
    % is m, and the smallest exact two-sided p with n problems is 2^(1-n)
    table_testable = m * 2^(1 - num_problems) < 0.05;

    pairwise_file = fullfile(tables_dir, 'pairwise_wilcoxon.tex');
    fid = fopen(pairwise_file, 'w');
    if fid == -1
        error('generate_statistical_tables:openFailed', 'Cannot open %s', pairwise_file);
    end
    cleanup1 = onCleanup(@() fclose(fid));

    fprintf(fid, '\\begin{table}[h]\n');
    fprintf(fid, '\\centering\n');
    fprintf(fid, ['\\caption{Pairwise comparison: Wilcoxon signed-rank over %d problems ' ...
        '(per-problem mean RPD), Holm-adjusted across %d pairs; row vs column, ' ...
        'W/L = problems where the row variant is better/worse}\n'], num_problems, m);

    col_spec = '|l|';
    for v = 1:num_variants
        col_spec = [col_spec, 'c|'];
    end
    fprintf(fid, '\\begin{tabular}{%s}\n', col_spec);
    fprintf(fid, '\\hline\n');

    fprintf(fid, ' ');
    for v = 1:num_variants
        fprintf(fid, ' & %s', results(1).variants(v).name);
    end
    fprintf(fid, ' \\\\ \\hline\n');

    for i = 1:num_variants
        fprintf(fid, '%s', results(1).variants(i).name);
        for j = 1:num_variants
            if j <= i
                fprintf(fid, ' & ---');
                continue;
            end
            k = find(pairs(:, 1) == i & pairs(:, 2) == j);
            wl = sprintf('(%d/%d)', wins(k), losses(k));
            if n_eff(k) == 0
                fprintf(fid, ' & identical');
            elseif n_eff(k) <= 5 || ~table_testable
                % 2^(1-n_eff) >= 0.05: this pair cannot reach p < 0.05
                fprintf(fid, ' & untestable %s', wl);
            else
                fprintf(fid, ' & %s%s %s', format_p(p_adj(k)), stars(p_adj(k)), wl);
            end
        end
        fprintf(fid, ' \\\\ \\hline\n');
    end

    fprintf(fid, '\\end{tabular}\n');
    fprintf(fid, '\\par\\vspace{2mm}\n');
    if ~table_testable
        fprintf(fid, ['\\footnotesize{Too few problems (%d) for %d variants: ' ...
            'no pair can reach $p<0.05$ after Holm (needs $%d \\cdot 2^{1-n} < 0.05$).}\n'], ...
            num_problems, num_variants, m);
    else
        fprintf(fid, ['\\footnotesize{Holm-adjusted: * $p<0.05$, ** $p<0.01$, *** $p<0.001$. ' ...
            'untestable: 5 or fewer problems differ, so $p<0.05$ is unreachable.}\n']);
    end
    fprintf(fid, '\\par\\footnotesize{%s}\n', budget_note);
    fprintf(fid, '\\end{table}\n');
    clear cleanup1;

    % === 2. Friedman test ===
    [fri_p, fri_chi2, fri_ranks, fri_method] = friedman_test(rpd_matrix);

    friedman_file = fullfile(tables_dir, 'friedman_test.tex');
    fid = fopen(friedman_file, 'w');
    if fid == -1
        error('generate_statistical_tables:openFailed', 'Cannot open %s', friedman_file);
    end
    cleanup2 = onCleanup(@() fclose(fid));

    fprintf(fid, '\\begin{table}[h]\n');
    fprintf(fid, '\\centering\n');
    fprintf(fid, '\\caption{Friedman Test — Variant Rankings}\n');
    fprintf(fid, '\\begin{tabular}{|l|r|r|}\n');
    fprintf(fid, '\\hline\n');
    fprintf(fid, 'Variant & ARPD (\\%%) & Mean Rank \\\\ \\hline\n');

    arpd = mean(rpd_matrix, 1);
    for v = 1:num_variants
        fprintf(fid, '%s & %.2f & %.2f \\\\ \\hline\n', ...
            results(1).variants(v).name, arpd(v), fri_ranks(v));
    end

    fprintf(fid, '\\hline\n');
    % The p is exact (within-problem rank permutations) when the design is
    % small enough to enumerate, else the chi-square approximation (NINJA-1309)
    if strcmp(fri_method, 'exact')
        method_label = 'exact';
    else
        method_label = '$\\chi^2$ approx.';
    end
    fprintf(fid, ['\\multicolumn{3}{|l|}{$\\chi^2 = %.2f$, $df = %d$, $p = %.4f$ (' ...
        method_label ')'], fri_chi2, num_variants - 1, fri_p);
    if fri_p < 0.001
        fprintf(fid, ' ***');
    elseif fri_p < 0.01
        fprintf(fid, ' **');
    elseif fri_p < 0.05
        fprintf(fid, ' *');
    end
    fprintf(fid, '} \\\\ \\hline\n');

    fprintf(fid, '\\end{tabular}\n');
    fprintf(fid, '\\par\\vspace{2mm}\n');
    fprintf(fid, '\\par\\footnotesize{%s}\n', budget_note);
    fprintf(fid, '\\end{table}\n');
    clear cleanup2;

    % === 3. Comprehensive summary table ===
    summary_file = fullfile(tables_dir, 'comprehensive_summary.tex');
    fid = fopen(summary_file, 'w');
    if fid == -1
        error('generate_statistical_tables:openFailed', 'Cannot open %s', summary_file);
    end
    cleanup3 = onCleanup(@() fclose(fid));

    fprintf(fid, '\\begin{table}[h]\n');
    fprintf(fid, '\\centering\n');
    fprintf(fid, '\\caption{Comprehensive Results Summary — %d Taillard Instances}\n', num_problems);

    col_spec = '|l|';
    for v = 1:num_variants
        col_spec = [col_spec, 'r|'];
    end
    fprintf(fid, '\\begin{tabular}{%s}\n', col_spec);
    fprintf(fid, '\\hline\n');

    % Header
    fprintf(fid, 'Metric');
    for v = 1:num_variants
        fprintf(fid, ' & %s', results(1).variants(v).name);
    end
    fprintf(fid, ' \\\\ \\hline\n');

    % ARPD
    % Bold every variant whose printed value equals the best printed value:
    % two variants that read the same are bolded together (NINJA-1303)
    fprintf(fid, 'ARPD (\\%%)');
    for v = 1:num_variants
        if is_best_printed(arpd, v)
            fprintf(fid, ' & \\textbf{%.2f}', arpd(v));
        else
            fprintf(fid, ' & %.2f', arpd(v));
        end
    end
    fprintf(fid, ' \\\\ \\hline\n');

    % Std of RPD
    fprintf(fid, 'Std RPD');
    for v = 1:num_variants
        fprintf(fid, ' & %.2f', std(rpd_all{v}));
    end
    fprintf(fid, ' \\\\ \\hline\n');

    % Best RPD
    fprintf(fid, 'Best RPD (\\%%)');
    for v = 1:num_variants
        fprintf(fid, ' & %.2f', min(rpd_all{v}));
    end
    fprintf(fid, ' \\\\ \\hline\n');

    % Worst RPD
    fprintf(fid, 'Worst RPD (\\%%)');
    for v = 1:num_variants
        fprintf(fid, ' & %.2f', max(rpd_all{v}));
    end
    fprintf(fid, ' \\\\ \\hline\n');

    % Friedman rank
    fprintf(fid, 'Friedman Rank');
    for v = 1:num_variants
        if is_best_printed(fri_ranks, v)
            fprintf(fid, ' & \\textbf{%.2f}', fri_ranks(v));
        else
            fprintf(fid, ' & %.2f', fri_ranks(v));
        end
    end
    fprintf(fid, ' \\\\ \\hline\n');

    % Mean evaluations (mean over runs, then problems)
    fprintf(fid, 'Mean evals');
    for v = 1:num_variants
        fprintf(fid, ' & %.0f', mean_evals(v));
    end
    fprintf(fid, ' \\\\ \\hline\n');

    % Problems won: the variant is the sole lowest mean RPD. Problems where
    % it shares the lowest are counted apart, never as a win (NINJA-1303)
    won = zeros(1, num_variants);
    tied = zeros(1, num_variants);
    for p = 1:num_problems
        best = tied_ranks(rpd_matrix(p, :)) == 1;
        if sum(best) == 1
            won = won + best;
        else
            tied = tied + best;
        end
    end
    fprintf(fid, 'Problems Won');
    fprintf(fid, ' & %d/%d', [won; repmat(num_problems, 1, num_variants)]);
    fprintf(fid, ' \\\\ \\hline\n');
    fprintf(fid, 'Problems Tied');
    fprintf(fid, ' & %d/%d', [tied; repmat(num_problems, 1, num_variants)]);
    fprintf(fid, ' \\\\ \\hline\n');

    fprintf(fid, '\\end{tabular}\n');
    fprintf(fid, '\\end{table}\n');
    clear cleanup3;

    fprintf('Statistical tables: pairwise Wilcoxon, Friedman test, comprehensive summary\n');
end


function tf = is_best_printed(x, v)
% True when x(v), printed with two decimals, equals the lowest printed value
    shown = round(x * 100);
    tf = shown(v) == min(shown);
end

function s = format_p(p)
    if p < 0.001
        s = '$<$0.001';
    else
        s = sprintf('%.3f', p);
    end
end

function s = stars(p)
    if p < 0.001
        s = '***';
    elseif p < 0.01
        s = '**';
    elseif p < 0.05
        s = '*';
    else
        s = '';
    end
end

