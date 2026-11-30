function pdf = compile_report(results_dir, name, question)
% COMPILE_REPORT Put a scenario's tables and figures into report.pdf
%
%   pdf = compile_report('results/scenarios/smoke/', 'smoke', 'What it asks')
%
% Writes <results_dir>/report.tex with every table under tables/ (summary
% and statistics first) and every PNG under figures/, lists the GIF
% animations by path, and runs pdflatex on it when available.
%
% Returns the path of report.pdf, or '' when it could not be compiled.
    pdf = '';
    tex = fullfile(results_dir, 'report.tex');
    fid = fopen(tex, 'w');
    if fid == -1
        warning('run_scenario:texFailed', 'Cannot write %s', tex);
        return;
    end
    fprintf(fid, '\\documentclass{article}\n\\usepackage[margin=1.5cm]{geometry}\n');
    fprintf(fid, '\\usepackage{graphicx}\n\\usepackage{float}\n\\begin{document}\n');
    fprintf(fid, '\\section*{Scenario: %s}\n%s\n\n', latex_escape(name), latex_escape(question));
    order = {'comprehensive_summary', 'pairwise_wilcoxon', 'friedman_test', 'variant_comparison'};
    tables = dir(fullfile(results_dir, 'tables', '*.tex'));
    names = {tables.name};
    for t = [cellfun(@(o) [o '.tex'], order, 'UniformOutput', false), sort(setdiff(names, ...
            cellfun(@(o) [o '.tex'], order, 'UniformOutput', false)))]
        if any(strcmp(names, t{1}))
            fprintf(fid, '\\input{tables/%s}\n', t{1});
        end
    end
    fprintf(fid, '\\clearpage\n');
    figs = dir(fullfile(results_dir, 'figures', '*.png'));
    for f = 1:numel(figs)
        fprintf(fid, ['\\begin{figure}[H]\\centering\\includegraphics[width=0.8\\linewidth]' ...
            '{figures/%s}\\caption{%s}\\end{figure}\n'], figs(f).name, latex_escape(figs(f).name));
    end
    gifs = dir(fullfile(results_dir, 'figures', '*.gif'));
    if ~isempty(gifs)
        fprintf(fid, '\\section*{Animations (open the files)}\n\\begin{itemize}\n');
        for g = 1:numel(gifs)
            fprintf(fid, '\\item figures/%s\n', latex_escape(gifs(g).name));
        end
        fprintf(fid, '\\end{itemize}\n');
    end
    fprintf(fid, '\\end{document}\n');
    fclose(fid);

    [st, ~] = system('command -v pdflatex');
    if st ~= 0
        warning('run_scenario:noLatex', 'pdflatex not found: %s left uncompiled', tex);
        return;
    end
    cmd = sprintf('cd %s && pdflatex -interaction=nonstopmode -halt-on-error report.tex > report.log 2>&1', ...
        shell_quote(results_dir));
    [st, ~] = system(cmd);
    if st == 0
        pdf = fullfile(results_dir, 'report.pdf');
    else
        warning('run_scenario:latexFailed', 'pdflatex failed; see %s', fullfile(results_dir, 'report.log'));
    end
end

function t = latex_escape(s)
% Escape the characters LaTeX treats as special in running text
    map = struct('c', {'\', '_', '%', '&', '#', '$', '{', '}', '~', '^'}, ...
        'r', {'\textbackslash{}', '\_', '\%', '\&', '\#', '\$', '\{', '\}', ...
              '\textasciitilde{}', '\textasciicircum{}'});
    t = '';
    for ch = s
        k = find(strcmp({map.c}, ch), 1);
        if isempty(k)
            t = [t, ch];
        else
            t = [t, map(k).r];
        end
    end
end

