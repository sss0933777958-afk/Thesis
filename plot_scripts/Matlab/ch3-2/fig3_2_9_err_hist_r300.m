% FIG3_2_9_ERR_HIST_R300  [ADDED 2026-12-12 user] cf. reference paper Fig. 7(R): modeling errors of the eighteen-parameter
%   model calibrated at r_w = 150 um (N_c = 55, baseline data + flux constraint), evaluated on ALL grid nodes within
%   300 um of the workspace centre, split into |p| <= 150 um (red) and 150 um < |p| <= 300 um (blue).
%   [MODIFIED 2026-12-12 user] model re-calibrated at r_w = 300 um (not the 150 um model); blue inner, red outer.
%   Same error definition / style as fig3_2_4_err_hist.m; percentages relative to ALL errors within 300 um (user 2026-12-12).
%   Output : thesis/figures/ch3/ch3-2/fig3-2-9_err_hist_r300.png
clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
CAL    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell';
addpath(fullfile(CAL, 'function', 'hexapole'), fullfile(CAL, 'common_path'));
MATD   = fullfile(CAL, 'data', 'long2016_hexapole_halfcut', '.mat');
% [MODIFIED 2026-12-12 user] b_0.02 (variant maxwell) + flux constraint, 10 % rule: N_c = 43 / 55
FILE   = 'calib_current_maxwell_sph1mm_0p05_fcons_axshN115_R300_eighteen.mat';   % [2026-12-13 user] thesis data = 0.05 mm (long_fei_sphere1mm_0p05.aedt, variant maxwell_sph1mm_0p05), N_c = 115 (was ...fcons_axshN127_R300_eighteen.mat)
%   % [MODIFIED 2026-12-12 user] eighteen-parameter RE-CALIBRATED at r_w = 300 um (N_c = 127, baseline)
R_IN   = 150e-6;  R_EV = 300e-6;                   % inner group / evaluation sphere [m]
NAMES  = {'{\itr}\leq150\mum', '150<{\itr}\leq300\mum'};   % [MODIFIED 2026-12-12 user] tex, bold (figure-style legend)

% ---- style (figure-style.md) ----
FS = 60;  FSLEG = 45;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];  COL = {CB, CR};  FA = 1;   % [2026-12-12 user] opaque; red (outer) drawn first, blue (inner) on top   % [MODIFIED 2026-12-12 user] blue = r <= 150, red = 150 < r <= 300   % [2026-12-12 user] transparency restored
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

M  = load(fullfile(MATD, FILE), 'l_hat', 'e', 'G');
S  = build_S_(M.l_hat, make_Pc_(M.e, cfg.Pc_base), P);
r  = S * M.G - B;
E  = sqrt(sum(reshape(r, 3, []).^2, 1)).';         % ||e_ij|| [mT]; ordering: point index fastest, then excitation j
rad = repmat(sqrt(sum(P.^2, 2)), size(B, 2), 1);   % radius per error value: point index fastest, then excitation
in = rad <= R_IN + 1e-12;
ERR = {E(in), E(~in)};
for g = 1:2
    fprintf('%-24s %5d nodes | error mean %.4f  std %.4f  max %.4f mT\n', NAMES{g}, numel(ERR{g}) / size(B, 2), ...
            mean(ERR{g}), std(ERR{g}), max(ERR{g}));
end
fprintf('NMAE in r<=150: %.3f %% | 150<r<=300: %.3f %%\n', sum(ERR{1}) / sum(bn(in)) * 100, sum(ERR{2}) / sum(bn(~in)) * 100);

% ---- histogram (shared edges, percentage of each model's own count) ----
emax  = max(cellfun(@max, ERR));
edges = 0 : BINW : ceil(emax / BINW) * BINW;
ctr   = edges(1:end-1) + BINW / 2;
PC    = cell(1, 2);
for m = 1:2, PC{m} = histcounts(ERR{m}, edges) / numel(E) * 100; end   % [MODIFIED 2026-12-12 user] % of ALL errors within 300 um (one histogram, two colours)

% x: three equally spaced ticks, step = multiple of 0.1 mT, frame [0, 4 s] covering the largest error
sx = ceil(emax / 4 / 0.1) * 0.1;   xt = sx * (1:3);   xl = [0, 4 * sx];   % [2026-12-12 user] figure-style: frame covers the data range (largest error)
for m = 1:2, fprintf('%s: %.3f %% of errors > %.1f mT\n', NAMES{m}, 100 * mean(ERR{m} > xl(2)), xl(2)); end
% y: three equally spaced ticks, frame [0, 4 s]
ymax = max(cellfun(@max, PC));
sy = nice_step_(ymax / 4);   yt = sy * (1:3);   yl = [0, 4 * sy];

fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
hold(ax, 'on');
h = gobjects(1, 2);
for m = [2 1]   % [MODIFIED 2026-12-12 user] blue (outer) first, red (inner) on top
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
lg = legend(ax, h, NAMES, 'Location', 'northeast', 'FontSize', FSLEG, 'FontWeight', 'bold', 'Interpreter', 'tex');
lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig3-2-9_err_hist_r300.png');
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
