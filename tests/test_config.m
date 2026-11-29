function test_config()
% TEST_CONFIG - Test configuration loading and validation

    fprintf('  Testing configuration system...\n');

    %% Test 1: Load defaults (no file)
    fprintf('    [1/6] Default config...');
    config = load_config();
    assert(config.population_size == 500, 'Default population_size should be 500');
    assert(config.max_generations == 100, 'Default max_generations should be 100');
    assert(config.num_runs == 30, 'Default num_runs should be 30');
    assert(isempty(config.random_seed), 'Default random_seed should be empty');
    assert(strcmp(config.fitness_function, 'evaluate_makespan'), ...
        'Default fitness_function should be evaluate_makespan');
    fprintf(' done\n');

    %% Test 2: Load from file
    fprintf('    [2/6] Load from JSON...');
    config = load_config('config/quick_test.json');
    assert(config.population_size == 100, 'quick_test population_size should be 100');
    assert(config.max_generations == 20, 'quick_test max_generations should be 20');
    assert(config.num_runs == 3, 'quick_test num_runs should be 3');
    fprintf(' done\n');

    %% Test 3: Missing fields use defaults
    fprintf('    [3/6] Default merging...');
    assert(config.selection_ratio == 0.5, 'Missing fields should use defaults');
    fprintf(' done\n');

    %% Test 4: Missing file throws error
    fprintf('    [4/6] Missing file error...');
    threw_error = false;
    try
        load_config('nonexistent_file.json');
    catch
        threw_error = true;
    end
    assert(threw_error, 'Should throw error for missing file');
    fprintf(' done\n');

    %% Test 5: Variants loaded from config
    fprintf('    [5/6] Variant config...');
    config = load_config('config/default.json');
    assert(isstruct(config.variants), 'variants should be a struct array');
    assert(length(config.variants) >= 2, 'Should have at least 2 variants');
    assert(strcmp(config.variants(1).name, 'normal'), 'First variant should be "normal"');
    assert(strcmp(config.variants(2).name, 'selective'), 'Second variant should be "selective"');
    assert(strcmp(config.variants(1).init_method, 'neh'), 'Variant should have init_method');
    assert(strcmp(config.variants(1).crossover, 'ox1'), 'Variant should have crossover');
    fprintf(' done\n');

    %% Test 6: JADE is experimental: a variant that enables it warns, and
    % no default variant or shipped config enables it
    fprintf('    [6/6] JADE variant warns as experimental...');
    for c = {'', 'config/default.json', 'config/quick_test.json', 'config/ablation.json'}
        cfg = load_config(c{1});
        for v = 1:numel(cfg.variants)
            assert(~(isfield(cfg.variants(v), 'jade') && cfg.variants(v).jade), ...
                sprintf('%s: variant %s enables JADE', c{1}, cfg.variants(v).name));
        end
    end
    jade_cfg = [tempname() '.json'];
    cleanup_cfg = onCleanup(@() delete(jade_cfg));
    fid = fopen(jade_cfg, 'w');
    fprintf(fid, '{"variants": [{"name": "j", "jade": true}, {"name": "plain", "jade": false}]}');
    fclose(fid);
    lastwarn('');
    warning('off', 'load_config:experimentalJade');   % keep the suite output quiet
    cfg = load_config(jade_cfg);
    warning('on', 'load_config:experimentalJade');
    [msg, id] = lastwarn();
    assert(strcmp(id, 'load_config:experimentalJade'), ...
        sprintf('expected load_config:experimentalJade, got "%s"', id));
    assert(~isempty(strfind(msg, '"j"')) && isempty(strfind(msg, 'plain')), ...
        sprintf('warning should name only the JADE variant: %s', msg));
    assert(cfg.variants(1).jade, 'the JADE variant still loads: experimental, not removed');
    fprintf(' done\n');

    fprintf('  All config tests passed!\n');
end
