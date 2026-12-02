function cmd = imagemagick_command()
% IMAGEMAGICK_COMMAND The ImageMagick executable to stitch GIFs with
%
%   cmd = imagemagick_command()
%
% Returns 'magick' (ImageMagick 7) when it is on the PATH, otherwise
% 'convert' (ImageMagick 6, e.g. Ubuntu's package), which takes the same
% arguments for the GIF commands used here. If neither exists the caller's
% system() call fails and it warns as before.

    if system('command -v magick >/dev/null 2>&1') == 0
        cmd = 'magick';
    else
        cmd = 'convert';
    end
end
