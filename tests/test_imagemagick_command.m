function test_imagemagick_command()
% TEST_IMAGEMAGICK_COMMAND - GIFs stitch with ImageMagick 7 or 6
%
% ImageMagick 7 installs `magick`; Ubuntu's ImageMagick 6 (the CI runner)
% installs only `convert`, which takes the same arguments. The animations
% must use whichever is on the PATH.

    fprintf('  Testing ImageMagick command choice...\n');
    old_path = getenv('PATH');
    d = tempname(); mkdir(d);
    cleanup = onCleanup(@() restore(old_path, d));

    fprintf('    [1/2] Only convert on the PATH...');
    make_exe(fullfile(d, 'convert'));
    setenv('PATH', d);   % only the fakes: the runner may have its own magick
    assert(strcmp(imagemagick_command(), 'convert'), 'should fall back to convert');
    fprintf(' done\n');

    fprintf('    [2/2] magick preferred when present...');
    make_exe(fullfile(d, 'magick'));
    assert(strcmp(imagemagick_command(), 'magick'), 'should prefer magick');
    fprintf(' done\n');

    fprintf('  All ImageMagick command tests passed!\n');
end

function make_exe(p)
    fid = fopen(p, 'w'); fprintf(fid, '#!/bin/sh\nexit 0\n'); fclose(fid);
    system(sprintf('/bin/chmod +x %s', shell_quote(p)));
end

function restore(old_path, d)
    setenv('PATH', old_path);
    confirm_recursive_rmdir(false, 'local');
    rmdir(d, 's');
end
