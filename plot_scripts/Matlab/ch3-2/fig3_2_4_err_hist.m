% FIG3_2_4_ERR_HIST  [ADDED 2026-12-11 user] Modeling-error histogram of the two calibrated multi-charge models
%   (thesis Sec. 3.2.3), single-parameter (blue) and eighteen-parameter (red) overlaid.
%   Models : FEM_sim Flux/Maxwell data/long2016_hexapole_halfcut/.mat/
%            calib_current_maxwell_sph06_0p01_fcons_axshN79_R150_single.mat   (N_c = 79)
%            calib_current_maxwell_sph06_0p01_fcons_axshN49_R150_eighteen.mat (N_c = 49)
%            (sph_0.6 field, flux-conservation constraint 1'eta_j = 0); l_hat, e and G (6 x N_I charges) used as stored.
%   Data   : ALL .fld grid points with |p| <= 150 um of variant maxwell_sph06_0p01 (export\No gap\sph_0.6\p<k>_cart_0p01.fld),
%            actuator frame, all six excitations (cfg.select_ball) -> out-of-sample evaluation.
%   Error  : e_ij = || b_FEM(p_i, I_j) - S(p_i / l_hat, e) G(:, j) ||  [mT], one value per grid point x excitation.
%   NMAE   : sum_ij e_ij / sum_ij ||b_FEM(p_i, I_j)|| x 100 %  (same definition as FEM_sim solve_current.m).
%   Style  : FEM_sim .claude/rules/figure-style.md (FS 60, FSLEG 45, LWBOX 5, square 14.5 in, bars without edges,
%            x ends labelled by text, y ends unlabelled, three equally spaced ticks, x tick step = multiple of 0.1).
%   Output : thesis/figures/ch3/ch3-2/fig3-2-4_err_hist.png

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
CAL    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell';
addpath(fullfile(CAL, 'function', 'hexapole'), fullfile(CAL, 'common_path'));
MATD   = fullfile(CAL, 'data', 'long2016_hexapole_halfcut', '.mat');
% [MODIFIED 2026-12-12 user] b_0.02 (variant maxwell) + flux constraint, 10 % rule: N_c = 43 / 55
FILES  = {'calib_current_maxwell_sph1mm_0p05_fcons_axshN43_R150_single.mat', ...   % [2026-12-13 user] thesis data = 0.05 mm (long_fei_sphere1mm_0p05.aedt, variant maxwell_sph1mm_0p05)   % [2026-12-12 user] thesis data = baseline\ (variant maxwell)
          'calib_current_maxwell_sph1mm_0p05_fcons_axshN55_R150_eighteen.mat'};
NAMES  = {'Single-parameter', 'Eighteen-parameter'};
R_EV   = 150e-6;                                   % evaluation sphere [m]

% ---- style (figure-style.md) ----
FS = 60;  FSLEG = 45;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];  COL = {CB, CR};  FA = 0.60;
AXPOS = [0.215 0.175 0.700 0.725];
BINW  = 2.8e-3;                                    % bin width [mT] (= 2.8 uT, as FEM_sim plot_err_hist_overlay.m)

% ---- evaluation data ----
cfg = model_config('long2016_hexapole_halfcut', 'tip40um');
raw = extract_maxwell_data(cfg, 'all', 'maxwell_sph1mm_0p05');   % [2026-12-13 user] thesis data = 0.05 mm (long_fei_sphere1mm_0p05.aedt, variant maxwell_sph1mm_0p05) (was 'maxwell')
%   % [2026-12-12 user] thesis data = baseline\ (variant maxwell; NOT the b_0.02 folder)
ad  = build_actuator_data(raw, cfg);
[P, B, np] = cfg.select_ball(ad, R_EV);            % P np x 3 [m], B 3np x 6 [mT]
bn = sqrt(sum(reshape(B, 3, []).^2, 1)).';          % ||b_FEM|| per point x excitation
fprintf('evaluation: %d grid points x %d excitations\n', np, size(B, 2));

ERR = cell(1, 2);
for m = 1:2
    M  = load(fullfile(MATD, FILES{m}), 'l_hat', 'e', 'G', 'NMAE');
    S  = build_S_(M.l_hat, make_Pc_(M.e, cfg.Pc_base), P);
    r  = S * M.G - B;                                % residual 3np x 6 [mT]
    ERR{m} = sqrt(sum(reshape(r, 3, []).^2, 1)).';  % ||e_ij|| [mT]
    nmae = sum(ERR{m}) / sum(bn) * 100;
    fprintf('%-18s l = %.2f um | NMAE = %.3f %% (stored in .mat: %.3f %%) | error mean %.4f  std %.4f  max %.4f mT\n', ...
            NAMES{m}, M.l_hat * 1e6, nmae, M.NMAE, mean(ERR{m}), std(ERR{m}), max(ERR{m}));
    if m == 2, fprintf('single/eighteen: mean %.4f x, std %.4f x\n', mean(ERR{1}) / mean(ERR{2}), std(ERR{1}) / std(ERR{2})); end   % [ADDED 2026-12-13] ratios quoted in the text
end

% ---- histogram (shared edges, percentage of each model's own count) ----
emax  = max(cellfun(@max, ERR));
edges = 0 : BINW : ceil(emax / BINW) * BINW;
ctr   = edges(1:end-1) + BINW / 2;
PC    = cell(1, 2);
for m = 1:2, PC{m} = histcounts(ERR{m}, edges) / numel(ERR{m}) * 100; end

% x: three equally spaced ticks, step = multiple of 0.1 mT, frame [0, 4 s] covering the largest error
sx = ceil(emax / 4 / 0.1) * 0.1;   xt = sx * (1:3);   xl = [0, 4 * sx];
% y: three equally spaced ticks, frame [0, 4 s]
ymax = max(cellfun(@max, PC));
sy = nice_step_(ymax / 4);   yt = sy * (1:3);   yl = [0, 4 * sy];

fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
hold(ax, 'on');
h = gobjects(1, 2);
for m = 1:2
    h(m) = bar(ax, ctr, PC{m}, 1, 'FaceColor', COL{m}, 'EdgeColor', 'none', 'FaceAlpha', FA);
end
xlim(ax, xl);  ylim(ax, yl);
set(ax, 'XTick', xt, 'YTick', yt, 'XTickLabel', compose('%g', xt), 'YTickLabel', compose('%g', yt), ...
    'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', ...
    'TickDir', 'in', 'TickLength', [0.02 0.02]);
ytx = yl(1) - 0.064 * diff(yl);
for xv = xl
    text(ax, xv, ytx, sprintf('%g', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, ...
         'FontWeight', 'bold', 'Clipping', 'off');
end
xlabel(ax, 'Modeling error (mT)', 'Interpreter', 'latex', 'FontSize', FSLAB);
ylabel(ax, 'Percentage count (\%)', 'Interpreter', 'latex', 'FontSize', FSLAB);
lg = legend(ax, h, NAMES, 'Location', 'northeast', 'FontSize', FSLEG, 'FontWeight', 'bold');
lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig3-2-4_err_hist.png');
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('wrote %s | bins %d x %.1f uT | xlim [0 %g] ticks %s | ylim [0 %g] ticks %s\n', out, numel(ctr), ...
        BINW * 1e3, xl(2), mat2str(xt), yl(2), mat2str(yt));

% =====================================================================================
function s = nice_step_(x)
% smallest step from {1, 1.5, 2, 2.5, 3, 4, 5, 6, 8} x 10^k that is >= x
    k = floor(log10(x));   c = [1 1.5 2 2.5 3 4 5 6 8 10] * 10^k;
    s = c(find(c >= x - 1e-12, 1));
end

function Pc = make_Pc_(e17, Pc_base)          % same as FEM_sim fitting.m / solve_current.m
    E = zeros(3, 6);
    E(:,1) = e17(1:3);   E(:,2) = e17(4:6);   E(:,3) = e17(7:9);
    E(:,4) = e17(10:12); E(:,5) = e17(13:15);
    E(1,6) = e17(16);    E(2,6) = e17(17);
    E(3,6) = e17(1) - e17(4) + e17(8) - e17(11) + e17(15);
    Pc = Pc_base + E;
end

function S = build_S_(l_hat, Pc, P)             % same as FEM_sim fitting.m / solve_current.m
    Np = size(P, 1);   pbar = P / l_hat;   S = zeros(3 * Np, 6);
    for k = 1:6
        d = pbar - Pc(:, k).';   r3 = sum(d.^2, 2).^1.5;
        S(:, k) = reshape((d ./ r3).', 3 * Np, 1);
    end
end
