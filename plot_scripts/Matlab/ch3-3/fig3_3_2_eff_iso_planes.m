% FIG3_3_2_EFF_ISO_PLANES  [ADDED 2026-12-14 thesis user] Sec. 3.3: efficiency index E(p) and isotropy index kappa(p)
%   on the three actuator-frame planes x_a y_a, y_a z_a, x_a z_a through the workspace centre, r <= r_w = 150 um.
%   [MODIFIED 2026-12-14 user] SINGLE-parameter model (calibrated with r_w = 150 um, N_c = 43) evaluated up to r = 500 um,
%   drawn in the style of the reference paper Figs. 10-11 (round maps, polar grid, actuator arrows, red pole labels).
%   Model : (was eighteen-parameter N_c = 55) single-parameter current model (0.05 mm data, flux constraint):
%           FEM_sim .../data/long2016_hexapole_halfcut/.mat/calib_current_maxwell_sph1mm_0p05_fcons_axshN55_R150_eighteen.mat
%           BG_I(p) = S(p / l_hat, e_hat) * BH_I, BH_I = gI_hat * KI_bar (thesis Eqs. (3.67)); SVD -> sigma_1..3;
%           E = (sigma_1 sigma_2 sigma_3)^(1/3) [mT/A], kappa = sigma_3 / sigma_1 (Eqs. (3.71)(3.72)).
%   The indices are analytic functions of p -> evaluated on a fine grid (GRID um) and drawn as continuous maps.
%   Layout: 3 x 2 (columns = planes, row 1 = E, row 2 = kappa); one shared colour bar per row (jet, figure-style rule 14);
%           pole labels P1...P6 at the ends of the actuator axes (u_1 = +x_a -> P1, -x_a -> P2, +y_a -> P3, -y_a -> P4,
%           +z_a -> P5, -z_a -> P6).
%   Style : FEM_sim figure-style.md (FS 60, LWBOX 5, square panels).
%   Output: thesis/figures/ch3/ch3-2/fig3-3-2_eff_iso_planes.png (folder chosen by the user)

clearvars -except MODEL; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
% [2026-12-22 user] MODEL switch: 'single' (N_c = 43) -> fig3-3-2_eff_iso_planes.png;
%                                'eighteen' (N_c = 55) -> fig3-3-2_eff_iso_planes_eighteen.png
if ~exist('MODEL', 'var'), MODEL = 'single'; end
MDIR = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell\data\long2016_hexapole_halfcut\.mat\';
switch MODEL
    case 'single',   MATF = [MDIR 'calib_current_maxwell_sph1mm_0p05_fcons_axshN43_R150_single.mat'];  SUF = '';
    case 'eighteen', MATF = [MDIR 'calib_current_maxwell_sph1mm_0p05_fcons_axshN55_R150_eighteen.mat']; SUF = '_eighteen';
end

RW = 0.15;  GRID = 0.0012;                           % [2026-12-22 user] evaluation radius = workspace 150 um, grid step [mm] (2026-12-14: 0.5 / 0.004)
% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  FSP = 50;       % FSP: pole labels
W = 14.5;                                            % one square panel [in]
LIM = 0.186;  RP = 0.1695;                           % [2026-12-22] x0.3 with RW (was 0.62 / 0.565)
  CRED = [0.85 0.10 0.10];   % view half-width, pole-label radius [mm], label colour (rule 11 red)
RG = [0.0375 0.075 0.1125];  AL = 0.039;             % [2026-12-22] x0.3 with RW (was [0.125 0.25 0.375] / 0.13)
  FSAX = 85;   % [2026-12-14 user] larger x_a / y_a / z_a labels                % polar-grid circles [mm], actuator-arrow length [mm]

% ---- model ----
M = load(MATF, 'l_hat', 'e', 'gI_hat', 'KI_bar');
l = M.l_hat * 1e3;                                    % [mm]
H = M.gI_hat * M.KI_bar;                              % BH_I [mT/A], paper pole order
U = [1 -1 0 0 0 0; 0 0 1 -1 0 0; 0 0 0 0 1 -1];
Pc = U + make_E_(M.e);                                % normalised charge positions (actuator frame)

% ---- planes: {horizontal axis, vertical axis, name, poles at +h, -h, +v, -v} ----
PL = {1, 2, {'x','y'}, {'P1','P2','P3','P4'};
      2, 3, {'y','z'}, {'P3','P4','P5','P6'};
      1, 3, {'x','z'}, {'P1','P2','P5','P6'}};
g = -RW:GRID:RW;  [HH, VV] = meshgrid(g, g);  IN = HH.^2 + VV.^2 <= RW^2 + 1e-12;
EF = cell(3,1);  KA = cell(3,1);
for k = 1:3
    Ek = nan(size(HH));  Kk = nan(size(HH));
    for n = find(IN).'
        p = zeros(3,1);  p(PL{k,1}) = HH(n);  p(PL{k,2}) = VV(n);
        s = svd(S_(p / l, Pc) * H);
        Ek(n) = prod(s)^(1/3);  Kk(n) = s(3) / s(1);
    end
    EF{k} = Ek;  KA{k} = Kk;
    fprintf('plane %s%s: E %.3f .. %.3f mT/A | kappa %.4f .. %.4f\n', PL{k,3}{:}, ...
            min(Ek(IN)), max(Ek(IN)), min(Kk(IN)), max(Kk(IN)));
end
s0 = svd(S_([0;0;0], Pc) * H);
fprintf('centre: sigma %s mT/A, E %.3f mT/A, kappa %.4f\n', mat2str(s0.', 5), prod(s0)^(1/3), s0(3)/s0(1));

% ---- figure: [MODIFIED 2026-12-14 user, option A] portrait layout -- 3 rows (planes) x 2 columns (left E, right kappa),
%      one vertical colour bar to the right of each column (user) (the 3-column version printed too small at \textwidth) ----
COLW = 1.15;  ROWH = 1.12;  CBW = 0.55;              % panel pitch [panel widths]; colour-bar block width (right of each column)
FW = W * 2 * (COLW + CBW);  FH = W * (3*ROWH);
fig = figure('Units', 'inches', 'Position', [0.5 0.5 FW FH], 'Color', 'w', 'Visible', 'off');
AXL = 0.04;  AXB = 0.04;  AXS = 0.92;                % axes inside one square panel (fraction of W)
COLD = {EF, '$\mathcal{E}$ (mT/A)';  KA, '$\kappa$'};
t = linspace(0, 2*pi, 721);
for c = 1:2
    D = COLD{c, 1};
    lo = min(cellfun(@(A) min(A(IN)), D));  hi = max(cellfun(@(A) max(A(IN)), D));
    [cl, ct] = cbar_ticks_([lo hi]);
    for k = 1:3
        x0 = (c-1) * (COLW + CBW) * W + (COLW - 1)/2 * W + AXL * W;
        y0 = (3 - k) * ROWH * W + (ROWH - 1)/2 * W + AXB * W;
        ax = axes(fig, 'Units', 'inches', 'Position', [x0 y0 AXS*W AXS*W]);
        ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
        imagesc(ax, g, g, D{k}, 'AlphaData', double(IN));
        set(ax, 'YDir', 'normal');  colormap(ax, jet(256));  clim(ax, cl);
        % polar grid: concentric circles + radial lines every 45 deg
        for rg = RG, plot(ax, rg*cos(t), rg*sin(t), '-', 'Color', [0.25 0.25 0.25], 'LineWidth', 1.5); end
        for th = (0:45:315) * pi/180
            plot(ax, [0 RW*cos(th)], [0 RW*sin(th)], '-', 'Color', [0.25 0.25 0.25], 'LineWidth', 1.5);
        end
        plot(ax, RW*cos(t), RW*sin(t), 'k-', 'LineWidth', LWBOX);       % workspace boundary r = 150 um
        % actuator-frame arrows at the centre
        quiver(ax, 0, 0, AL, 0, 0, 'k', 'LineWidth', 4, 'MaxHeadSize', 0.6);
        quiver(ax, 0, 0, 0, AL, 0, 'k', 'LineWidth', 4, 'MaxHeadSize', 0.6);
        text(ax, AL + 0.0045, -0.0135, sprintf('$%s_a$', PL{k,3}{1}), 'Interpreter', 'latex', 'FontSize', FSAX, ...
             'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
        text(ax, -0.0105, AL + 0.0045, sprintf('$%s_a$', PL{k,3}{2}), 'Interpreter', 'latex', 'FontSize', FSAX, ...
             'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');
        % pole labels (red) outside the workspace boundary
        pos = [RP 0; -RP 0; 0 RP; 0 -RP];  ha = {'left','right','center','center'};  va = {'middle','middle','bottom','top'};
        for q = 1:4
            text(ax, pos(q,1), pos(q,2), PL{k,4}{q}, 'FontSize', FS, 'FontWeight', 'bold', 'Color', CRED, ...
                 'HorizontalAlignment', ha{q}, 'VerticalAlignment', va{q}, 'Clipping', 'off');
        end
        axis(ax, 'equal');  xlim(ax, [-LIM LIM]);  ylim(ax, [-LIM LIM]);  axis(ax, 'off');
    end
    % [2026-12-14 user] shared vertical colour bar to the RIGHT of this column (middle two thirds of the column height)
    cbx = ((c-1) * (COLW + CBW) + COLW + 0.03) * W;  cbw = 0.045 * W;  cby = 0.5 * ROWH * W;  cbh = 2 * ROWH * W;
    cax = axes(fig, 'Units', 'inches', 'Position', [cbx cby 0.01 cbh], 'Visible', 'off');
    colormap(cax, jet(256));  clim(cax, cl);
    cb = colorbar(cax, 'Units', 'inches');
    cb.Position = [cbx cby cbw cbh];
    cb.Limits = cl;  cb.Ticks = ct;  cb.TickLabels = compose('%g', ct);
    cb.LineWidth = LWBOX;  cb.FontSize = FS;  cb.FontWeight = 'bold';
    cb.Label.String = COLD{c, 2};  cb.Label.Interpreter = 'latex';  cb.Label.FontSize = FSLAB;
    fprintf('column %d colour bar [%g %g], ticks %s\n', c, cl, mat2str(ct));
end
fig.PaperUnits = 'inches';  fig.PaperSize = [FW FH];  fig.PaperPosition = [0 0 FW FH];
out = fullfile(OUTDIR, ['fig3-3-2_eff_iso_planes' SUF '.png']);
print(fig, out, '-dpng', '-r100');  close(fig);
fprintf('wrote %s\n', out);

% =====================================================================================
function S = S_(pb, Pc)                               % 3 x 6 spatial-distribution matrix at normalised position pb
    S = zeros(3, 6);
    for i = 1:6, d = pb - Pc(:, i);  S(:, i) = d / norm(d)^3;  end
end
function E = make_E_(e)                               % 17 offsets -> 3 x 6 (e6z constraint), as FEM_sim fitting.m
    E = zeros(3, 6);  E(:,1) = e(1:3);  E(:,2) = e(4:6);  E(:,3) = e(7:9);  E(:,4) = e(10:12);  E(:,5) = e(13:15);
    E(1,6) = e(16);  E(2,6) = e(17);  E(3,6) = e(1) - e(4) + e(8) - e(11) + e(15);
end
function [cl, ct] = cbar_ticks_(mm)                   % figure-style.md colour-bar rule
    lo = mm(1);  hi = mm(2);
    q = min(1, 10^(floor(log10(hi)) - 2));
    lo = floor(lo / q) * q;  hi = ceil(hi / q) * q;  cl = [lo hi];
    % step from {1, 2, 2.5, 5} x 10^k with (hi - lo)/s in [3, 5]; if none exists, the one closest to 4 intervals
    cand = [];
    for kk = floor(log10(hi - lo)) - 2 : floor(log10(hi - lo)) + 1
        cand = [cand, [1 2 2.5 5] * 10^kk];          %#ok<AGROW>
    end
    n = (hi - lo) ./ cand;  ok = n >= 3 & n <= 5;
    if any(ok), best = min(cand(ok)); else, [~, ib] = min(abs(n - 4)); best = cand(ib); end
    mid = (ceil(lo / best) : floor(hi / best)) * best;
    mid = mid(mid - lo >= best/2 - 1e-12 & hi - mid >= best/2 - 1e-12);
    ct = round([lo, mid, hi], 10);  cl = ct([1 end]);   % [2026-12-14] same rounded ends, else the lower end label is dropped
end
