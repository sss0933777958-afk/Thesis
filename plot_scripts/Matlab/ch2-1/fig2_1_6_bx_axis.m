% FIG2_1_6_BX_AXIS  FEM b_x on the pole axis at the calibration points of Sec. 2.1.3 and the fitted
%   single-charge model, four pole shapes (2 x 2, (a)-(d) as in Fig. 2.4).
%   Thesis: Sec. 2.1.3, Eq. (2.15): x_i = 0.01 + (i-1)*dx mm, dx = 0.01 mm, N_c = 50 (0.01-0.5 mm),
%           Eq. (2.14) b_x = g_c I / (1 + x/l)^2 fitted by Eqs. (2.16)-(2.18) (1-D search on l, closed-form g_c),
%           origin of the fit at the pole tip, x_i measured from the tip as in Eq. (2.16) (user 2026-12-02;
%           was the first calibration point: same curve, l 10 um larger); values = Table 2.1 ((d) panel: L0, see below).
%   Data  : D:\Maxwell_sim\Single_pole\export\<case>_cyl_L1\B.fld (Maxwell points-file export, L1 mesh,
%           user 2026-12-01; first 50 of axis_100.pts, raw FEM values, no interpolation).
%           Export frame: pole body along +x, points at x < 0  ->  thesis x = -x, thesis b_x = -B_x.
%   Output: thesis/figures/ch2/ch2-1/fig2-1-6_bx_axis.png
%   Style : FEM_sim .claude/rules/figure-style.md (FS 60, FSLEG 45, LWBOX 5, square panels, legend for 2 series).

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
EXPD   = 'D:\Maxwell_sim\Single_pole\export';
OUTDIR = fullfile(THESIS, 'figures', 'ch2', 'ch2-1');

GRID = {'cylinder_sharp_tip', 'cylinder_half_sharp_tip'; ...
        'Slant_pole_block',   'Flat_pole_block'};          % (c): 45-deg knife edge; (d): flat plate, axis on the mid-plane z = -1.5 (user 2026-12-03)
% export suffix per panel: (a)(b)(c) L1 (_cyl_L1); (d) Flat_pole_block (mid-plane axis z = -1.5) L0 (_cyl, 0.02 mm, converged pass 3) for figure AND
% Table 2.1 (user 2026-12-03): its L1 run stopped at pass 1 (out of memory) and rippled at 0.45-0.5 mm
SUFFIX = containers.Map({'cylinder_sharp_tip', 'cylinder_half_sharp_tip', 'Slant_pole_block', 'Flat_pole_block'}, ...
                        {'_cyl_L1', '_cyl_L1', '_cyl_L1', '_cyl'});
NC = 50;  DX = 0.01;  I = 1;                     % calibration points, current [A]

% ---- data + fit ----
[nr, nc] = size(GRID);
S = struct('x', {}, 'bx', {}, 'l', {}, 'g', {});
for k = 1:numel(GRID)
    D  = read_fld_(fullfile(EXPD, [GRID{k} SUFFIX(GRID{k})], 'B.fld'));
    x  = -D(1:NC, 1);  bx = -D(1:NC, 4) * 1e3;                  % thesis frame [mm], [mT]
    assert(all(abs(diff(x) - DX) < 1e-9) && abs(x(1) - 0.01) < 1e-9, '%s: unexpected points', GRID{k});
    u  = x;                                                     % fit origin = pole tip (Eq. 2.16)
    w  = @(l) 1 ./ (1 + u / l).^2;
    J  = @(lg) sum(bx.^2) - sum(bx .* w(10^lg))^2 / sum(w(10^lg).^2);   % Eq. (2.18)
    l  = 10^fminbnd(J, -3, 1, optimset('TolX', 1e-10));        % [mm]
    g  = sum(bx .* w(l)) / sum(w(l).^2) / I;                    % Eq. (2.17) [mT/A]
    r  = g * I * w(l) - bx;
    fprintf('%-24s %-7s l = %7.2f um, g_c = %6.2f mT/A, RMSE = %.3f mT\n', GRID{k}, SUFFIX(GRID{k}), ...
            l * 1e3, g, sqrt(mean(r.^2)));
    S(k) = struct('x', x, 'bx', bx, 'l', l, 'g', g);
end

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  FSLEG = 45;  LWBOX = 5.0;  MS = 22;  LWM = 3.0;  LWL = 7.0;   % larger markers, thicker line (user 2026-12-02)
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
W = 14.5;                                    % one panel canvas [in]
AXPOS = [0.215 0.160 0.700 0.700];
BOXW = AXPOS(3) * W;
XLIM = [0 0.5];  XTK = 0.1:0.1:0.4;          % ends labelled with text (rule 4); 0.1 steps (rule 8 over rule 5)
% [MODIFIED 2026-12-07 user] thesis-wide panel spacing at \includegraphics width 1.0\textwidth:
%   horizontal blank between columns = 3.3 mm, vertical blank between rows = 5.4 mm on the page.
%   DCW / DCH [in] widen/narrow the column / row cells; values from gap measurements of the output.
%   [FIX 2026-12-07] DCW now changes ONLY the step between columns (x0 = (c-1)*(CW+DCW)), so the outer
%   right margin is unchanged (shrinking CW itself clipped the right-most tick label).
DCW = -1.0931;  DCH = -0.0475;   % measured 8.68 / 5.42 mm -> 3.3 / 5.4 mm
CW = W;  CAPH = 1.3;  CH = 13.3 + CAPH + DCH;      % same cell layout as fig2_1_5_calib_points.m

WG = nc * CW + (nc - 1) * DCW;  HG = nr * CH;
fig = figure('Units', 'inches', 'Position', [1 1 WG HG], 'Color', 'w', 'Visible', 'off');
for r = 1:nr
    for c = 1:nc
        k  = sub2ind([nr nc], r, c);
        x0 = (c - 1) * (CW + DCW) + AXPOS(1) * W;
        y0 = (nr - r) * CH + CAPH + AXPOS(2) * W;
        ax = axes(fig, 'Units', 'normalized', 'Position', [x0 / WG, y0 / HG, BOXW / WG, BOXW / HG]);
        AX(r, c) = ax;                                          %#ok<SAGROW>
        ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
        hold(ax, 'on');
        dpt = DX / diff(XLIM) * BOXW * 72;                     % point spacing on the canvas [pt]
        ms  = min(MS, 1.1 * dpt);
        xm  = linspace(XLIM(1), XLIM(2), 500)';                % model drawn over the whole window, from x = 0 (user 2026-12-02)
        hF = plot(ax, S(k).x, S(k).bx, 'o', 'MarkerSize', ms, 'MarkerFaceColor', 'none', ...
                  'MarkerEdgeColor', CB, 'LineWidth', LWM);
        bm = S(k).g * I ./ (1 + xm / S(k).l).^2;
        hM = plot(ax, xm, bm, '-', 'Color', CR, 'LineWidth', LWL);
        uistack(hF, 'top');
        [ylo, yhi, ytk] = yticks_([S(k).bx; bm]);
        if strcmp(GRID{k}, 'Flat_pole_block')                    % (d): integer ticks 3/6/9, top 12 (integer ticks, user 2026-12-03)
            ylo = 0;  yhi = 12;  ytk = [3 6 9];
        end
        xlim(ax, XLIM);  ylim(ax, [ylo yhi]);
        set(ax, 'XTick', XTK, 'YTick', ytk, 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, ...
            'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
        yt = ylo - 0.064 * (yhi - ylo);
        text(ax, XLIM(1), yt, '0',   'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
        text(ax, XLIM(2), yt, '0.5', 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
        xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
        ylabel(ax, '$b_x$ (mT)', 'Interpreter', 'latex', 'FontSize', FSLAB);
        lg = legend(ax, [hF hM], {'FEM', 'Model'}, 'Location', 'northeast', 'FontSize', FSLEG, 'FontWeight', 'bold');
        lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
        yc = ylo - (AXPOS(2) * W + CAPH * 0.45) / BOXW * (yhi - ylo);
        text(ax, mean(XLIM), yc, ['(' char('a' + (r - 1) * nc + c - 1) ')'], 'Interpreter', 'latex', ...
             'FontSize', FSLAB, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Clipping', 'off');
    end
end
% [ADDED 2026-12-07 user] y-axis titles at the same distance from every box (left-most automatic position)
drawnow;
YLX = zeros(size(AX));
for k = 1:numel(AX), AX(k).YLabel.Units = 'normalized';  YLX(k) = AX(k).YLabel.Position(1); end
for k = 1:numel(AX), p = AX(k).YLabel.Position;  p(1) = min(YLX(:));  AX(k).YLabel.Position = p; end
fprintf('ylabel x (box units) before: %s -> all %.4f\n', mat2str(YLX(:)', 4), min(YLX(:)));
fig.PaperUnits = 'inches';  fig.PaperSize = [WG HG];  fig.PaperPosition = [0 0 WG HG];
print(fig, fullfile(OUTDIR, 'fig2-1-6_bx_axis.png'), '-dpng', '-r150');
close(fig);
fprintf('wrote %s\n', fullfile(OUTDIR, 'fig2-1-6_bx_axis.png'));

% =====================================================================================
function [lo, hi, tk] = yticks_(v)
% Vertical axis: lo = 0 (b_x > 0 on the axis), three equal ticks s, 2s, 3s, hi = 4s (rule 5); ends not
% labelled (rule 4).  hi keeps a 2 % margin above the data.  s = tidy step from {1,2,2.5,5}x10^k unless it
% wastes more than 20 % of the frame compared with a two-significant-figure step (figure-style.md).
    vmax = 1.02 * max(v);  assert(min(v) > 0, 'b_x is not positive on the axis');
    e = 10^floor(log10(vmax / 4));
    for m = [1 2 2.5 5 10]
        sn = m * e;
        if 4 * sn >= vmax, break; end
    end
    e2 = 10^(floor(log10(vmax / 4)) - 1);
    s2 = ceil(vmax / 4 / e2) * e2;                            % two significant figures
    if sn > 1.2 * s2, s = s2; else, s = sn; end
    lo = 0;  hi = 4 * s;  tk = s * (1:3);
end

function D = read_fld_(f)
% Maxwell points-file .fld: two header lines, then x y z [mm]  Bx By Bz [T].
    fid = fopen(f, 'r');  assert(fid > 0, 'cannot open %s', f);
    fgetl(fid); fgetl(fid);
    C = textscan(fid, '%f %f %f %f %f %f', 'CollectOutput', true);
    fclose(fid);
    D = C{1};
end
