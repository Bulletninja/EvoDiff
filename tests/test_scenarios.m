function test_scenarios()
% TEST_SCENARIOS - Every catalogued scenario loads as written
%
% load_config silently keeps its default variants when jsondecode returns
% a cell array (variants with different field sets), so each scenario's
% loaded variant names are compared with the JSON's own.

    fprintf('  Testing scenario catalogue...\n');

    s = scenarios();
    fprintf('    [1/2] Catalogue entries are complete and unique...');
    assert(numel(s) >= 4, 'catalogue should list the scenarios');
    assert(numel(unique({s.name})) == numel(s), 'scenario names must be unique');
    fprintf(' done\n');

    fprintf('    [2/2] Each config loads as written...');
    for k = 1:numel(s)
        lastwarn('');
        warning('off', 'load_config:experimentalJade');
        cfg = load_config(s(k).config);
        warning('on', 'load_config:experimentalJade');
        [msg, id] = lastwarn();
        assert(~strcmp(id, 'load_config:unknownField'), sprintf('%s: %s', s(k).name, msg));
        raw = jsondecode(fileread(s(k).config));
        assert(isstruct(raw.variants), ...
            sprintf('%s: variants have different fields, load_config would ignore them', s(k).name));
        assert(isequal({cfg.variants.name}, {raw.variants.name}), ...
            sprintf('%s: loaded variants differ from the file', s(k).name));
        assert(strcmp(cfg.results_dir, ['results/scenarios/' s(k).name '/']), ...
            sprintf('%s: results_dir should be results/scenarios/%s/', s(k).name, s(k).name));
        probs = load_problems(cfg.problem_file);
        assert(all(s(k).problems >= 1 & s(k).problems <= numel(probs)), ...
            sprintf('%s: problem indices out of range', s(k).name));
    end
    fprintf(' done\n');

    fprintf('  All scenario tests passed!\n');
end
