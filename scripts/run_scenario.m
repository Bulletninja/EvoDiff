function out = run_scenario(name)
% RUN_SCENARIO Run a catalogued experiment and produce its full report
%
%   out = run_scenario('smoke')
%
% Runs the scenario's benchmark (run_benchmark), then generate_report
% (per-problem tables, convergence, Gantt and utilization plots, heat
% matrix, profiles, violin, bump chart, GIF animations, statistical
% tables), then compiles the tables and PNG figures into report.pdf when
% pdflatex is available. See scenarios() for the catalogue.
%
% Returns struct: .name, .result_path (.mat), .results_dir, .pdf ('' if
% not compiled), .minutes, .failed_runs (runs that crashed; their rows are
% zeros and must not be read as results)

    catalogue = scenarios();
    k = find(strcmp({catalogue.name}, name));
    if isempty(k)
        error('run_scenario:unknown', 'Unknown scenario "%s". Known: %s', ...
            name, strjoin({catalogue.name}, ', '));
    end
    s = catalogue(k);

    t0 = tic;
    out.name = name;
    out.result_path = run_benchmark(s.config, s.problems);
    saved = load(out.result_path);
    out.results_dir = saved.config.results_dir;
    generate_report(saved.results, saved.config);
    out.pdf = compile_report(out.results_dir, name, s.question);
    out.minutes = toc(t0) / 60;
    out.failed_runs = count_failed_runs(saved.results);
    fprintf('SCENARIO %s done in %.1f min, %d failed runs: %s\n', ...
        name, out.minutes, out.failed_runs, out.results_dir);
    if ~isempty(out.pdf)
        fprintf('REPORT_PDF=%s\n', out.pdf);
    end
end
