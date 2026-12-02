function s = scenarios()
% SCENARIOS Catalogue of runnable experiments, smallest first
%
% Each entry names a config under config/scenarios/, the problems it runs,
% what question it answers, and its measured wall time (empty until run).
% Run one with run_scenario('<name>'); results, figures, animations,
% tables and a compiled report.pdf land in its results_dir.
%
% Returns struct array: .name, .config, .problems ([] = all), .question,
% .measured_minutes

    s = struct('name', {}, 'config', {}, 'problems', {}, 'question', {}, ...
        'measured_minutes', {});

    s(end+1) = entry('smoke', 1:3, ...
        'Does the whole pipeline produce every artifact? normal vs selective, 3 problems.', 1.0);
    s(end+1) = entry('jade_vs_ox1', 1:5, ...
        'Experimental JADE against OX1 on 20x10 (load_config warns by design).', 3.1);
    s(end+1) = entry('large_20x20', 1:5, ...
        'normal vs selective on the hardest instances (20 jobs x 20 machines).', 5.9);
    s(end+1) = entry('ablation', [], ...
        'What each component adds: baseline, +NEH, +OX1, +LS, +PopRed on all 10 20x5.', 6.8);
    s(end+1) = entry('default_full', [], ...
        'The full benchmark: NP 500, 100 generations, 30 runs, 10 problems. Hours.', 155.6);
end

function e = entry(name, problems, question, minutes)
    e = struct('name', name, 'config', fullfile('config', 'scenarios', [name '.json']), ...
        'problems', problems, 'question', question, 'measured_minutes', minutes);
end
