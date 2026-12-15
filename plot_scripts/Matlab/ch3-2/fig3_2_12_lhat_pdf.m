% FIG3_2_12_LHAT_PDF  [ADDED 2026-12-14 thesis user] Sec. 3.2.5 verification: histogram of the characteristic length l_hat
%   recalibrated with a different noise realization each time (single-parameter model, N_c = 43, r_w = 150 um, no flux
%   constraint), overlaid with the analytical Gaussian N(l_hat_o, sigma_l_hat^2), sigma_l_hat = k_l * sigma_n (red).
%   Data : FEM_sim Flux/Maxwell utils/data/long2016_hexapole_halfcut/calib_noise_sph1mm_0p05.mat
%          (utils/scripts/long2016_hexapole_halfcut/calib_noise.m, VARIANT maxwell_sph1mm_0p05, sigma_n = 0.0128 mT)
%   Style: FEM_sim figure-style.md (as plot/long2016_hexapole_halfcut/current/dl_hist.m, PDF mode): percentage per bin,
%          bars without edges, horizontal axis centred at round(l_hat_o), three ticks, ends labelled by text; no legend.
%   Output: thesis/figures/ch3/ch3-2/fig3-2-12_lhat_pdf.png

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
DAT    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell\utils\data\long2016_hexapole_halfcut';
q = load(fullfile(DAT, 'calib_noise_sph1mm_0p05.mat'), 'dl_fit', 'SIG2', 'SIG_L', 'SIG_U', 'NMC', 'l0');

FS = 60;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;  LWCRV = 6.0;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
XC = round(q.l0);  XT = XC + [-3 0 3];  XL = XC + [-6 6];  BINW = 0.25;     % um
lh = q.l0 + q.dl_fit;                                                       % recalibrated l_hat [um]
edges = XL(1):BINW:XL(2);
cnt = histcounts(lh, edges) / numel(lh) * 100;                             % percentage per bin
xg = linspace(XL(1), XL(2), 600);
pg = exp(-(xg - q.l0).^2 / (2*q.SIG_L^2)) / (sqrt(2*pi)*q.SIG_L) * BINW * 100;   % Gaussian, percentage per bin
fprintf('l_hat_o %.4f um | k_l %.4f um/mT | sigma_l_hat %.4f um (analytical) | recalibrated: mean %.4f, std %.4f um (%d)\n', ...
        q.l0, q.SIG_U, q.SIG_L, mean(lh), std(lh), q.NMC);

fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
ax = axes(fig, 'Units', 'normalized', 'Position', [0.215 0.175 0.700 0.725]);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
bar(ax, edges(1:end-1) + BINW/2, cnt, 1, 'FaceColor', CB, 'EdgeColor', 'none');
plot(ax, xg, pg, '-', 'Color', CR, 'LineWidth', LWCRV);
ym = max([cnt pg]);  st = 2;  YT = st:st:floor(ym*1.05/st)*st;  if numel(YT) > 3, st = 3; YT = st:st:floor(ym*1.05/st)*st; end
xlim(ax, XL);  ylim(ax, [0 YT(end) + st]);
set(ax, 'XTick', XT, 'YTick', YT, 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', ...
    'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
yl = ylim(ax);  yt = yl(1) - 0.064 * diff(yl);
for xv = XL
    text(ax, xv, yt, num2str(xv), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
end
xlabel(ax, '$\hat{\ell}$ ($\mu$m)', 'Interpreter', 'latex', 'FontSize', FSLAB);
ylabel(ax, 'Percentage count (\%)', 'Interpreter', 'latex', 'FontSize', FSLAB);
fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig3-2-12_lhat_pdf.png');
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('wrote %s\n', out);
