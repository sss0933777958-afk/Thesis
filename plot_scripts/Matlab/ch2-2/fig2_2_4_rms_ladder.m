% FIG2_2_4_RMS_LADDER  Calibration RMS vs number of calibration points N_c
%   (Sec. 2.3.5; thesis Eqs. (2.40)-(2.41): centre + N_r points on each of the six actuator axes,
%    r_w = 150 um, N_c = 6 N_r + 1, N_r = 1 ... 50 -> N_c = 7 ... 301),
%   single-parameter model (e = 0, blue points) and eighteen-parameter model (red points), one figure each.
%   RMS = sqrt(J / (3 * 6 * N_c - n_p)) [mT], J = cost of Eq. (2.47) at the calibrated l_hat (and e_hat);
%   [MODIFIED 2026-12-08 user] degrees-of-freedom corrected: n_p = number of fitted parameters
%   (single 1 + 36 = 37, eighteen 18 + 36 = 54; the 36 = entries of BH_I), same formula for every N_c.
%   Data  : FEM_sim .../Flux/Maxwell/utils/data/long2016_hexapole_halfcut/rms_ladder_<DATA>.mat
%           (utils/scripts/long2016_hexapole_halfcut/rms_ladder.m, SRC = 'cart', VARIANT = 'maxwell_sph07':
%            D:\Maxwell_sim\long2016_hexapole_halfcut\project\No gap\long_fei_sphere0p7mm.aedt,
%            DATA = 'sph07_cart0p01' -> p<k>_cart_0p01.fld (0.01 mm grid, used, user 2026-12-08);
%            DATA = 'sph07_cart'     -> p<k>_cart.fld (0.02 mm grid); trilinear interpolation)
%   Output: thesis/figures/ch2/ch2-2/fig2-2-4_rms_single.png, fig2-2-4_rms_eighteen.png
%   Style : FEM_sim .claude/rules/figure-style.md (FS 60, LWBOX 5, square 14.5 in, single series -> no legend,
%           x ends labelled by text, y ends unlabelled, three equally spaced ticks), points only.
%   [MODIFIED 2026-12-08 user] x = N_c (7 ... 301), x title 'Number of calibration points (N_c)',
%           single = blue / eighteen = red, y frame as tight as possible (ticks up to 3 significant digits).

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
DATD   = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell\utils\data\long2016_hexapole_halfcut';
OUTDIR = fullfile(THESIS, 'figures', 'ch2', 'ch2-2');

MOD = {'single', 'eighteen'};
COL = {[0.05 0.10 0.95], [0.85 0.10 0.10]};    % blue = single, red = eighteen (figure-style.md rule 11 RGB)

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  MS = 18;
W = 14.5;  AXPOS = [0.235 0.170 0.690 0.700];
X0 = 7;  X1 = 301;  XTK = [75 150 225];         % round ticks (rule 5: rounding wins over equal end gaps)
DATA = 'b002';                                  % [MODIFIED 2026-12-09 user] b_0.02 (long_fei.aedt; sph07 fields break the 3-fold pole symmetry)
% DATA = 'sph07_cart0p01';                      % (2026-12-08: 0.01 mm export of long_fei_sphere0p7mm.aedt, superseded)
% [ADDED 2026-12-08 user] eighteen: wider fixed y range so the 1e-5 mT point-set fluctuations stay below the
%   marker size (data unchanged); [] = automatic tight frame
NP   = [37, 54];                                % fitted parameters: l (+ 17 e) + 36 entries of BH_I
YFIX = {[], []};                                % [2026-12-08] dof-corrected RMS is monotone -> automatic tight frame for both
% (previous: eighteen fixed at [0.051 0.067] to hide point-set fluctuations of the uncorrected RMS)                     % [2026-12-08] plateau (0.0541 mT) near the bottom, wide range above (data max 0.0597)

S = load(fullfile(DATD, ['rms_ladder_' DATA '.mat']));
keep = S.N(:) <= X1;                            % [ADDED 2026-12-09] ladder may extend beyond N_c = 301 -> plot 7 ... 301 only
S.N = S.N(keep);  S.J = S.J(keep, :);
nc = S.N(:).';
assert(nc(1) == X0 && nc(end) == X1, 'expected N_c = 7 ... 301, got %d ... %d', nc(1), nc(end));
for m = 1:2
    r = sqrt(S.J(:, m) ./ (18 * S.N(:) - NP(m))).';
    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
    plot(ax, nc, r, 'o', 'MarkerSize', MS, 'MarkerFaceColor', COL{m}, 'MarkerEdgeColor', COL{m}, ...
         'LineStyle', 'none', 'Clipping', 'off');
    if isempty(YFIX{m}), [yl, yt] = ylim_band_(min(r), max(r));
    else, yl = YFIX{m};  yt = yl(1) + (1:3) * diff(yl) / 4;  end
    xlim(ax, [X0 X1]);  ylim(ax, yl);
    set(ax, 'XTick', XTK, 'YTick', yt, 'YTickLabel', compose('%g', yt), 'FontSize', FS, ...
        'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', 'TickDir', 'in', ...
        'TickLength', [0.02 0.02]);
    ytx = yl(1) - 0.064 * diff(yl);
    for xv = [X0 X1]
        text(ax, xv, ytx, sprintf('%d', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, ...
             'FontWeight', 'bold', 'Clipping', 'off');
    end
    xlabel(ax, 'Number of calibration points ($N_c$)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, 'RMSE (mT)', 'Interpreter', 'latex', 'FontSize', FSLAB);   % [2026-12-08 user] RMS -> RMSE
    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    out = fullfile(OUTDIR, sprintf('fig2-2-4_rms_%s.png', MOD{m}));
    print(fig, out, '-dpng', '-r150');
    close(fig);
    fprintf('wrote %s | RMS %.5f .. %.5f mT | ylim [%g %g] ticks %s\n', out, min(r), max(r), yl, mat2str(yt));
end

% =====================================================================================
function [yl, tk] = ylim_band_(lo, hi)
% Three equally spaced ticks, gap to both frame edges = one step; frame edges unlabelled.
% Step 1, 2, 2.5, 3, 4, 5, 6, 8 x 10^e; ticks with at most three significant digits.
% Tightest frame enclosing [lo, hi] (3 % margin) wins; among equal frames, the best centred.
    mg = 0.03 * (hi - lo);   e = floor(log10((hi - lo) / 4));
    best = [inf inf];   yl = [];   tk = [];
    for ee = e-1:e+1
        for c = [1 2 2.5 3 4 5 6 8]
            s = c * 10^ee;   q = s / 2;
            for y0 = (floor((lo - mg)/q) - 8 : floor((lo - mg)/q)) * q
                if y0 > lo - mg || y0 + 4*s < hi + mg, continue; end
                t = y0 + (1:3)*s;
                ok = all(abs(t) == 0 | abs(round(t ./ 10.^(floor(log10(abs(t))) - 2)) - ...
                         t ./ 10.^(floor(log10(abs(t))) - 2)) < 1e-6);
                if ~ok, continue; end
                sc = [4*s, abs(y0 + 2*s - (lo + hi)/2)];
                if sc(1) < best(1) - 1e-12 || (abs(sc(1) - best(1)) < 1e-12 && sc(2) < best(2))
                    best = sc;   yl = round([y0, y0 + 4*s], 12);   tk = round(y0 + (1:3)*s, 12);
                end
            end
        end
    end
end
