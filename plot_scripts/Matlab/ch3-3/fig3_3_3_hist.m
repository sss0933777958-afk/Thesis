% FIG3_3_3_HIST  [ADDED 2026-12-14 thesis user] Sec. 3.3: histograms of the efficiency index E and the isotropy index kappa
%   at ALL FEM grid nodes within r <= 500 um (iron nodes excluded by cfg.select_ball), computed with the single-parameter
%   model calibrated with r_w = 150 um (N_c = 43) -- cf. reference paper Fig. 12.
%   Data  : node positions of variant maxwell_sph1mm_0p05 (0.02 mm grid, export\No gap\long_fei_sphere1mm_0p05\p<k>_cart_0p02.fld)
%   Model : FEM_sim .../.mat/calib_current_maxwell_sph1mm_0p05_fcons_axshN43_R150_single.mat
%           BG_I(p) = S(p / l_hat) * gI_hat * KI_bar; E = (s1 s2 s3)^(1/3) [mT/A], kappa = s3 / s1.
%   Style : FEM_sim figure-style.md (FS 60, LWBOX 5, square 14.5 in, bars without edges, percentage count;
%           blue = E, red = kappa as in the reference paper; single series -> no legend).
%   Output: thesis/figures/ch3/ch3-2/fig3-3-3_hist_{eff,iso}.png

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
CAL    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell';
addpath(fullfile(CAL, 'function', 'hexapole'), fullfile(CAL, 'common_path'));
MATF   = fullfile(CAL, 'data', 'long2016_hexapole_halfcut', '.mat', 'calib_current_maxwell_sph1mm_0p05_fcons_axshN43_R150_single.mat');
R_EV   = 500e-6;                                    % evaluation sphere [m]

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
AXPOS = [0.215 0.175 0.700 0.725];

% ---- evaluation nodes (actuator frame) ----
cfg = model_config('long2016_hexapole_halfcut', 'tip40um');
raw = extract_maxwell_data(cfg, 'all', 'maxwell_sph1mm_0p05');
ad  = build_actuator_data(raw, cfg);
[P, ~, np] = cfg.select_ball(ad, R_EV);            % P np x 3 [m]
fprintf('evaluation: %d grid nodes with r <= %g um\n', np, R_EV * 1e6);

% ---- indices ----
M = load(MATF, 'l_hat', 'gI_hat', 'KI_bar');
H = M.gI_hat * M.KI_bar;   Pc = cfg.Pc_base;        % single-parameter: e = 0
EF = zeros(np, 1);  KA = zeros(np, 1);
for n = 1:np
    pb = P(n, :).' / M.l_hat;   S = zeros(3, 6);
    for i = 1:6, d = pb - Pc(:, i);  S(:, i) = d / norm(d)^3;  end
    s = svd(S * H);   EF(n) = prod(s)^(1/3);   KA(n) = s(3) / s(1);
end
rr = sqrt(sum(P.^2, 2)) * 1e6;                       % [um]
fprintf('E    : %.3f .. %.3f mT/A, mean %.3f, median %.3f | r<=150: %.3f .. %.3f\n', min(EF), max(EF), mean(EF), median(EF), ...
        min(EF(rr <= 150)), max(EF(rr <= 150)));
fprintf('kappa: %.4f .. %.4f, mean %.4f, median %.4f | r<=150: %.4f .. %.4f\n', min(KA), max(KA), mean(KA), median(KA), ...
        min(KA(rr <= 150)), max(KA(rr <= 150)));
for q = [0.5 0.8 0.9], fprintf('  kappa >= %.1f: %.2f %% of nodes\n', q, mean(KA >= q) * 100); end
% [ADDED 2026-12-14] statistics quoted in the text
fprintf('STAT E mean %.3f std %.3f | kappa mean %.4f std %.4f\n', mean(EF), std(EF), mean(KA), std(KA));
fprintf('STAT r<=150: %d nodes (%.2f %%)\n', sum(rr <= 150), mean(rr <= 150) * 100);
for q = [14 14.5 15.5 16], fprintf('STAT E < %.1f: %.2f %% | E > %.1f: %.2f %%\n', q, mean(EF < q) * 100, q, mean(EF > q) * 100); end
fprintf('STAT E in [14, 16]: %.2f %%\n', mean(EF >= 14 & EF <= 16) * 100);
for q = [0.3 0.5 0.8 0.9], fprintf('STAT kappa >= %.1f: %.2f %% | < %.1f: %.2f %%\n', q, mean(KA >= q) * 100, q, mean(KA < q) * 100); end
[~, ik] = max(KA);  fprintf('STAT kappa max %.4f at p = %s um (r = %.1f um)\n', KA(ik), mat2str(round(P(ik,:)*1e6, 1)), rr(ik));
ek = 12:0.05:18;  [~, ie] = max(histcounts(EF, ek));  fprintf('STAT E peak bin %.2f-%.2f\n', ek(ie), ek(ie+1));
kk = 0:0.01:1;    [~, ik2] = max(histcounts(KA, kk)); fprintf('STAT kappa peak bin %.2f-%.2f\n', kk(ik2), kk(ik2+1));
fprintf('STAT kappa>=0.8: r range %.1f - %.1f um, all within r<=%.1f\n', min(rr(KA>=0.8)), max(rr(KA>=0.8)), max(rr(KA>=0.8)));

% ---- two histograms ----
CAS = {EF, 0.05, [12 18], [13.5 15 16.5], '$\mathcal{E}$ (mT/A)', CB, 'eff';
       KA, 0.01, [0 1],   [0.25 0.5 0.75], '$\kappa$',            CR, 'iso'};
for c = 1:2
    X = CAS{c,1};  BW = CAS{c,2};  xl = CAS{c,3};  xt = CAS{c,4};
    edges = xl(1) : BW : xl(2);  ctr = edges(1:end-1) + BW/2;
    pc = histcounts(X, edges) / numel(X) * 100;
    sy = nice_step_(max(pc) / 4);  yt = sy * (1:3);  yl = [0, 4 * sy];
    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
    bar(ax, ctr, pc, 1, 'FaceColor', CAS{c,6}, 'EdgeColor', 'none');
    xlim(ax, xl);  ylim(ax, yl);
    set(ax, 'XTick', xt, 'YTick', yt, 'XTickLabel', compose('%g', xt), 'YTickLabel', compose('%g', yt), ...
        'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', ...
        'TickDir', 'in', 'TickLength', [0.02 0.02]);
    ytx = yl(1) - 0.064 * diff(yl);
    for xv = xl
        text(ax, xv, ytx, sprintf('%g', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, ...
             'FontWeight', 'bold', 'Clipping', 'off');
    end
    xlabel(ax, CAS{c,5}, 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, 'Percentage count (\%)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    out = fullfile(OUTDIR, sprintf('fig3-3-3_hist_%s.png', CAS{c,7}));
    print(fig, out, '-dpng', '-r150');  close(fig);
    fprintf('wrote %s | bin %g | ylim [0 %g]\n', out, BW, yl(2));
end

% =====================================================================================
function s = nice_step_(x)
% smallest step from {1, 1.5, 2, 2.5, 3, 4, 5, 6, 8} x 10^k that is >= x
    k = floor(log10(x));   c = [1 1.5 2 2.5 3 4 5 6 8 10] * 10^k;
    s = c(find(c >= x - 1e-12, 1));
end
