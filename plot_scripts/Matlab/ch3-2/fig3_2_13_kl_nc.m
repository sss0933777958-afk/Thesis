% FIG3_2_13_KL_NC  [ADDED 2026-12-14 thesis user] Sec. 3.2.5: sensitivity constant k_l (Eq. noise-kl) versus the number of
%   calibration points N_c = 6 N_r + 1 (N_r = 1..49 -> 7..295), single-parameter model, r_w = 150 um, no flux constraint.
%   Blue dots = k_l (all blue since 2026-12-14 user; previously red dot = N_c = 43 (the calibration points of Sec. 3.2.3 used for the verification).
%   Data : FEM_sim Flux/Maxwell utils/data/long2016_hexapole_halfcut/calib_noise_ladder_sph1mm_0p05.mat
%          (calib_noise.m LADDER = 1:49, VARIANT maxwell_sph1mm_0p05; SIG_U(:,1) = single-parameter k_l [um/mT])
%   Style: FEM_sim figure-style.md; x ends labelled by text; no legend (caption explains the red dot).
%   Output: thesis/figures/ch3/ch3-2/fig3-2-13_kl_nc.png

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
DAT    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell\utils\data\long2016_hexapole_halfcut';
q = load(fullfile(DAT, 'calib_noise_ladder_sph1mm_0p05.mat'), 'N', 'SIG_U');
N = q.N(:);  K = q.SIG_U(:, 1);

FS = 60;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;  MS = 14;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
XL = [N(1) N(end)];  XT = [75 150 225];  YT = [50 75 100];  YL = [25 125];
i43 = find(N == 43, 1);
fprintf('k_l: N_c = %d -> %.2f, N_c = 43 -> %.2f, N_c = %d -> %.2f um/mT\n', N(1), K(1), K(i43), N(end), K(end));

fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
ax = axes(fig, 'Units', 'normalized', 'Position', [0.215 0.175 0.700 0.725]);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
plot(ax, N, K, 'o', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB, 'Clipping', 'off');   % end dots not cut by the frame
% [MODIFIED 2026-12-14 user] N_c = 43 drawn blue like the other points (was red)
plot(ax, N(i43), K(i43), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB);
xlim(ax, XL);  ylim(ax, YL);
set(ax, 'XTick', XT, 'YTick', YT, 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', ...
    'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
yt = YL(1) - 0.064 * diff(YL);
for xv = XL
    text(ax, xv, yt, num2str(xv), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
end
xlabel(ax, 'Number of calibration points ($N_c$)', 'Interpreter', 'latex', 'FontSize', FSLAB);   % [MODIFIED 2026-12-14 user] (N_c) added, as Fig. 3.10
ylabel(ax, '$k_{\ell}$ ($\mu$m/mT)', 'Interpreter', 'latex', 'FontSize', FSLAB);
fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig3-2-13_kl_nc.png');
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('wrote %s\n', out);
