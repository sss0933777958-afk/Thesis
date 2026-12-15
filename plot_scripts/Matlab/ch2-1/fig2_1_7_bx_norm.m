% FIG2_1_7_BX_NORM  Decay shape of the axial field of the four pole shapes of Sec. 2.1.3: FEM b_x at the
%   calibration points divided by its own maximum (the first calibration point), four series overlaid.
%   Points: thesis Eq. (2.15), x_i = 0.01 + (i-1)*dx mm, dx = 0.01 mm, N_c = 50.
%   Data  : D:\Maxwell_sim\Single_pole\export\<case><suffix>\B.fld, same sources as fig2_1_6_bx_axis.m
%           ((a)(b)(c) L1 _cyl_L1; (d) Flat_pole_block mid-plane L0 _cyl, 2026-12-03).  Thesis x = -x, b_x = -B_x.
%   Output: thesis/figures/ch2/ch2-1/fig2-1-7_bx_norm.png
%   Style : FEM_sim .claude/rules/figure-style.md (FS 60, FSLEG 45, LWBOX 5, square, legend for multi-series).

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
EXPD   = 'D:\Maxwell_sim\Single_pole\export';
OUTDIR = fullfile(THESIS, 'figures', 'ch2', 'ch2-1');

CASES = {'cylinder_sharp_tip', '_cyl_L1', '(a)';
         'cylinder_half_sharp_tip', '_cyl_L1', '(b)';
         'Slant_pole_block', '_cyl_L1', '(c)';
         'Flat_pole_block', '_cyl', '(d)'};         % flat plate, mid-plane axis z = -1.5, L0 converged (user 2026-12-03)
NC = 50;  DX = 0.01;

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  FSLEG = 45;  LWBOX = 5.0;  MS = 18;  LWM = 3.0;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
COL = {CB, CR, [0 0 0], [0.10 0.60 0.10]};       % blue / red per rule 11; black, green for the other two
MRK = {'o', 's', '^', 'd'};
W = 14.5;  AXPOS = [0.215 0.160 0.700 0.700];
XLIM = [0 0.5];  XTK = 0.1:0.1:0.4;              % ends labelled with text (rule 4); 0.1 steps (rule 8)
YLIM = [0 1.2];  YTK = 0.3:0.3:0.9;              % three equal ticks, ends unlabelled (rules 4, 5)

fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
hold(ax, 'on');
h = gobjects(1, size(CASES, 1));
for k = 1:size(CASES, 1)
    D  = read_fld_(fullfile(EXPD, [CASES{k, 1} CASES{k, 2}], 'B.fld'));
    x  = -D(1:NC, 1);  bx = -D(1:NC, 4);
    assert(all(abs(diff(x) - DX) < 1e-9) && abs(x(1) - 0.01) < 1e-9, '%s: unexpected points', CASES{k, 1});
    bn = bx / max(bx);
    fprintf('%-24s %-7s b(0.5)/b_max = %.4f\n', CASES{k, 1}, CASES{k, 2}, bn(end));
    h(k) = plot(ax, x, bn, MRK{k}, 'MarkerSize', MS, 'MarkerFaceColor', 'none', ...
                'MarkerEdgeColor', COL{k}, 'LineWidth', LWM);
end
xlim(ax, XLIM);  ylim(ax, YLIM);
set(ax, 'XTick', XTK, 'YTick', YTK, 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, ...
    'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
yt = YLIM(1) - 0.064 * diff(YLIM);
text(ax, XLIM(1), yt, '0',   'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
text(ax, XLIM(2), yt, '0.5', 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
ylabel(ax, 'Normalized $b_x$', 'Interpreter', 'latex', 'FontSize', FSLAB);   % b_x / max b_x (user 2026-12-02)
lg = legend(ax, h, CASES(:, 3)', 'Location', 'northeast', 'FontSize', FSLEG, 'FontWeight', 'bold');
lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
lg.Units = 'normalized';  p = lg.Position;                % bold labels overflow the auto box: widen it,
lg.Position = [p(1) + p(3) - 1.15 * p(3) - 0.01, p(2) - 0.01, 1.15 * p(3), p(4)];   % keep it inside the frame
fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig2-1-7_bx_norm.png');
print(fig, out, '-dpng', '-r150');
close(fig);
fprintf('wrote %s\n', out);

% =====================================================================================
function D = read_fld_(f)
% Maxwell points-file .fld: two header lines, then x y z [mm]  Bx By Bz [T].
    fid = fopen(f, 'r');  assert(fid > 0, 'cannot open %s', f);
    fgetl(fid); fgetl(fid);
    C = textscan(fid, '%f %f %f %f %f %f', 'CollectOutput', true);
    fclose(fid);
    D = C{1};
end
