% FIG3_2_8_RMSE_R  [ADDED 2026-12-12 user] RMSE at the calibration points (at the N_c chosen per r_w) vs calibration radius r_w,
%   single-parameter (blue) and eighteen-parameter (red) multi-charge models, baseline data + flux constraint.
%   Data : FEM_sim Flux/Maxwell utils/data/long2016_hexapole_halfcut/rms_ladder_R_<DATA>.mat (rms_ladder.m R sweep; lad{k} =
%          [Nr N RMS_single RMS_eighteen] per r_w, Nc = chosen calibration-point number).
%   Style: FEM_sim .claude/rules/figure-style.md (FS 60, LWBOX 5, square 14.5 in, x ends labelled by text); log y axis
%          (values span three decades). x axis 25 ... 500 um (user); 499 um drawn at 500.
%   Output: thesis/figures/ch3/ch3-2/fig3-2-8_rmse_R.png
clear; clc;
HERE = fileparts(mfilename('fullpath'));  THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
DATA = 'b002_fcons_10pct_step25';  RDROP = [];   % [MODIFIED 2026-12-12 user] r_w = 25 um shown, x axis from 25 um
S = load(['G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell\utils\data\long2016_hexapole_halfcut\rms_ladder_R_' DATA '.mat']);
R = S.R_um(:);  E = nan(numel(R), 2);
for k = 1:numel(R)
    L = S.lad{k};
    for m = 1:2, E(k, m) = L(L(:, 2) == S.Nc(k, m), 2 + m); end
end
kp = ~ismember(round(R), RDROP);  R = R(kp);  E = E(kp, :);  R(abs(R - 499) < 1e-6) = 500;
fprintf('%5.0f  %.5f  %.5f\n', [R E].');

FS = 60;  FSLEG = 45;  LWBOX = 5.0;  W = 14.5;  MS = 20;  CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
XL = [25 500];  XT = [100 200 300 400];   % [MODIFIED 2026-12-12 user] x axis starts at 25 um
YL = [1e-3 1e1];  YT = [1e-2 1e-1 1e0];
fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
ax = axes(fig, 'Units', 'normalized', 'Position', [0.215 0.175 0.700 0.725]);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
h1 = plot(ax, R, E(:, 1), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB, 'LineStyle', 'none');
h2 = plot(ax, R, E(:, 2), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CR, 'MarkerEdgeColor', CR, 'LineStyle', 'none');
set(ax, 'YScale', 'log');  xlim(ax, XL);  ylim(ax, YL);
set(ax, 'XTick', XT, 'XTickLabel', compose('%g', XT), 'YTick', YT, 'FontSize', FS, 'FontWeight', 'bold', ...
    'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02], 'Clipping', 'off', ...
    'YMinorTick', 'off');
ytx = 10^(log10(YL(1)) - 0.064 * diff(log10(YL)));
for xv = XL
    text(ax, xv, ytx, sprintf('%g', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
end
xlabel(ax, 'Calibration radius $r_w$ ($\mu$m)', 'Interpreter', 'latex', 'FontSize', FS);
ylabel(ax, 'RMSE (mT)', 'Interpreter', 'latex', 'FontSize', FS);
lg = legend(ax, [h1 h2], {'Single-parameter', 'Eighteen-parameter'}, 'Location', 'northwest', 'FontSize', FSLEG, 'FontWeight', 'bold');
lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig3-2-8_rmse_R.png');
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('wrote %s\n', out);
