% FIG3_2_11_SENSOR_FIELD  [ADDED 2026-12-13 thesis user] Hall-sensor placement on the field of the sensor-region export,
%   side view of the y = 0 plane (global axes, origin = workspace centre).
%   [MODIFIED 2026-12-13 user] two panels + one colour bar; each panel shows BOTH poles P2 and P1:
%     left panel = coil 2 (P2) excited, right panel = coil 1 (P1) excited.
%   Frame (7 mm square, x [-3, 4], z [-2.1, 4.9] mm) contains the workspace centre, both pole tips and both d = 3 mm sensors (no centre marker);
%   sensor: green sensing region 0.30 mm x 0.10 mm, base 0.41 mm off the cone; red arrow = sensing direction n_k.
%   Pole outline: CAD cone + R40 um fillet (as fig3_2_5_sensor_geom.m).
%   Field : D:\Maxwell_sim\long2016_hexapole_halfcut\export\No gap\long_fei_sphere1mm_0p05\p<k>_sens.fld
%           (long_fei_sphere1mm_0p05.aedt, box enclosing the six sensor rings, 0.05 mm grid; nodes with y = 0 only,
%           drawn at the FEM nodes, no interpolation -- figure-style.md rule 10). Frame bottom z = -2.1 mm: the export
%           starts at z = -2.139 mm (relative to the centre).
%   Arrow style: as fig2_2_6_charge_pos.m (random-order greedy thinning RN of the box side, equal length, open heads,
%           colour = ||b||, jet, limits = min/max of all nodes in the two frames, extreme nodes always drawn); sign: excited pole = source.
%   Output: thesis/figures/ch3/ch3-2/fig3-2-11_sensor_field.png

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
FLD    = 'D:\Maxwell_sim\long2016_hexapole_halfcut\export\No gap\long_fei_sphere1mm_0p05';
CAL    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell';
addpath(fullfile(CAL, 'function', 'hexapole'), fullfile(CAL, 'common_path'));
c = model_config('long2016_hexapole_halfcut', 'tip40um');
DS = 3;  H = 0.41;  SR = 0.15;  ST = 0.10;      % d [mm] (illustration: 3 mm only), h, sensor radius, thickness [mm]
POLES = [2 1];                                  % poles drawn in every panel
COILS = [2 1];                                  % excited coil of the left / right panel
% [MODIFIED 2026-12-13 user] x frame [-3, 4] mm; square -> z [-2.1, 4.9] mm (bottom fixed by the export, z >= -2.139);
%   ticks step 2 mm, 1.5 mm from both frame ends
XL = [-3 4];  ZL = [-2.1 4.9];  XT = [-1.5 0.5 2.5];  ZT = [-0.6 1.4 3.4];

% ---- style ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  LWPOLE = 3.0;  LWA = 1.6;
CPOLE = [0.94 0.95 0.97];  CEDGE = [0.30 0.32 0.38];  CS = [0.10 0.65 0.25];  CR = [0.85 0.10 0.10];
RN = 0.019;  LAF = 0.8;   % [2026-12-13 user] same arrow density / length as fig2_2_6_charge_pos.m (0.01 mm data)
%   % [MODIFIED 2026-12-13 user] air arrows looked artificial at RN 0.013 / LAF 0.8
  HA = 0.35;  ANG = 25;  CMAP = jet(256);   % [MODIFIED 2026-12-13 user] lighter thinning (was RN 0.019)
OUTNAME = 'fig3-2-11_sensor_field.png';
% draft overrides through environment variables (SF_RN, SF_LAF, SF_OUT); unset = values above
if ~isempty(getenv('SF_RN')),  RN  = str2double(getenv('SF_RN'));  end
if ~isempty(getenv('SF_LAF')), LAF = str2double(getenv('SF_LAF')); end
LA = LAF * RN;

zc = c.SPH_OFST * 1e3;
[Gpos, Gnh, geo] = pole_sensor_geometry(c, struct('soff_lower', DS*1e-3, 'soff_upper', DS*1e-3, 'air', H*1e-3));
xz = @(p) [p(1); p(3)];
w = struct('lx', XL, 'lz', ZL);

D = cell(2, 1);   allB = [];
for k = 1:2
    ce = COILS(k);  t0 = tic;
    % [MODIFIED 2026-12-13 user] field = the shared y = 0 export p<k>_y0_wide.fld (0.01 mm; same file as fig2_2_6_charge_pos.m)
    A = readmatrix(fullfile(FLD, sprintf('p%d_y0_wide.fld', ce)), 'FileType', 'text', 'NumHeaderLines', 2);
    x = A(:, 1);  z = A(:, 3) - zc;  bx = A(:, 4);  bz = A(:, 6);  bm = sqrt(sum(A(:, 4:6).^2, 2)) * 1e3;
    clear A
    % [ADDED 2026-12-13 user] drop the single P1-tip surface node (0.410, -0.289) mm (2840.99 mT under coil 1) from the
    %   data of every coil, in both fig2_2_6_charge_pos.m and fig3_2_11_sensor_field.m, so the colour bars stay identical
    dropn = abs(x - 0.41) < 1e-6 & abs(z - (-0.289)) < 1e-3 & isempty(getenv('CB_LOG'));   % not in the log draft
    x = x(~dropn);  z = z(~dropn);  bx = bx(~dropn);  bz = bz(~dropn);  bm = bm(~dropn);

    % sign: excited pole = source -- inside the excited pole the flux runs towards its tip
    tip = [c.pole_tip_x(ce); c.pole_tip_z_wp(ce)] * 1e3;   ax_e = xz(geo.axis(:, ce));
    pr = tip + 1.0 * ax_e;   [~, j0] = min(hypot(x - pr(1), z - pr(2)));
    sg = -sign([bx(j0) bz(j0)] * ax_e);
    in = x >= XL(1) & x <= XL(2) & z >= ZL(1) & z <= ZL(2) & bm > 0;
    u = (x - XL(1)) / diff(XL);  v = (z - ZL(1)) / diff(ZL);
    % [MODIFIED 2026-12-13 user] colour limits = min / max of ALL nodes in the frame (actual data, not only the drawn
    %   arrows); those two extreme nodes are always kept by the thinning so both ends of the colour bar are visible.
    ii = find(in);  [~, imx] = max(bm(ii));  [~, imn] = min(bm(ii));
    keep = thin_(u, v, in, RN, 7, ii([imx imn]));
    D{k} = struct('x', x(keep), 'z', z(keep), 'bx', sg * bx(keep), 'bz', sg * bz(keep), 'b', bm(keep), ...
                  'L', LA * ones(nnz(keep), 1));
    allB = [allB; bm];                                                               %#ok<AGROW> whole plane (shared limits)
    [bs, o] = sort(bm(keep), 'descend');  xk = x(keep);  zk = z(keep);
    fprintf('coil %d: %d arrows | sign %+d | ||b|| %.2f .. %.1f mT | top 3:%s (%.1f min)\n', ce, nnz(keep), sg, ...
            min(bm(keep)), max(bm(keep)), sprintf(' %.1f@(%.3f,%.3f)', [bs(1:3) xk(o(1:3)) zk(o(1:3))]'), toc(t0) / 60);
end
[clo, chi, ctk] = cbar_ticks_([min(allB) max(allB)]);
% [MODIFIED 2026-12-13 user] colour-bar ends = the ACTUAL min / max of the data (thesis CLAUDE.md rule 3):
%   limits are the exact values; the end labels show them truncated (not rounded) to 2 decimals.
mn = min(allB);  mx = max(allB);  clo = mn;  chi = mx;
ctk = [mn, ctk(2:end-1), mx];   ctk = ctk([true, ctk(2:end-1) - mn >= 0.5*(ctk(3)-ctk(2)) & mx - ctk(2:end-1) >= 0.5*(ctk(3)-ctk(2)), true]);
ctl = arrayfun(@(t) sprintf('%g', t), ctk, 'UniformOutput', false);
ctl{1} = sprintf('%.2f', fix(mn*1e2)/1e2);  ctl{end} = sprintf('%.2f', fix(mx*1e2)/1e2);

% [DRAFT 2026-12-13 user] CB_LOG set -> logarithmic colour scale between the actual min / max (no node dropped);
%   middle ticks = decades at least half a decade from both ends; colours computed on log10 ||b||
if ~isempty(getenv('CB_LOG'))
    dec = 10.^(ceil(log10(mn)):floor(log10(mx)));
    dec = dec(log10(dec) - log10(mn) >= 0.5 & log10(mx) - log10(dec) >= 0.5);
    ctl = [{sprintf('%.2f', fix(mn*1e2)/1e2)}, arrayfun(@(t) sprintf('%g', t), dec, 'UniformOutput', false), ...
           {sprintf('%.2f', fix(mx*1e2)/1e2)}];
    ctk = log10([mn dec mx]);  clo = log10(mn);  chi = log10(mx);
    for kk_ = 1:numel(D), D{kk_}.b = log10(D{kk_}.b); end
    fprintf('LOG colour scale: %s\n', strjoin(ctl, ' '));
end
fprintf('||b|| colour-bar range (whole y0_wide plane, coils 1-2): min %.6f, max %.6f mT -> labels %s / %s\n', mn, mx, ctl{1}, ctl{end});

% ---- figure: two square panels + colour bar (layout as fig2_2_6_charge_pos.m) ----
W = 14.5;  AXPOS = [0.215 0.160 0.700 0.700];  BOXW = AXPOS(3) * W;  DCW = -0.1373;  CBW = 5.6;   % [2026-12-13] wider: 3-decimal colour-bar labels
WG = 2 * W + DCW + CBW;  HBOT = 1.3;  HG = W + HBOT;   % [2026-12-13 user] HBOT: strip below for the (a)(b) labels
fig = figure('Units', 'inches', 'Position', [0.5 0.5 WG HG], 'Color', 'w', 'Visible', 'off');
for k = 1:2
    S = D{k};
    x0 = (k - 1) * (W + DCW) + AXPOS(1) * W;  y0 = AXPOS(2) * W + HBOT;
    ax = axes(fig, 'Units', 'normalized', 'Position', [x0 / WG, y0 / HG, BOXW / WG, BOXW / HG]);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
    for p = POLES
        [body, ~, ~] = pole_body_(c, geo, p);
        patch(ax, body(1, :), body(2, :), CPOLE, 'EdgeColor', 'none');
    end
    draw_arrows_(ax, S, w, HA, ANG, LWA, CMAP, clo, chi);
    for p = POLES
        [~, edg, oth] = pole_body_(c, geo, p);
        plot(ax, edg(1, :), edg(2, :), '-', 'Color', CEDGE, 'LineWidth', LWPOLE);
        plot(ax, oth(1, :), oth(2, :), '-', 'Color', CEDGE, 'LineWidth', LWPOLE);
        n  = xz(Gnh(:, p));  n = n / norm(n);  tg = [-n(2); n(1)];                   % sensing region + n_k
        S0 = xz(Gpos(:, p)) * 1e3;
        R  = S0 + [tg * SR, tg * SR + n * ST, -tg * SR + n * ST, -tg * SR, tg * SR];
        fill(ax, R(1, :), R(2, :), CS, 'EdgeColor', 'k', 'LineWidth', 2.5);
        LAR = 0.50;  HL = 0.15;  HW = 0.095;  A0 = S0 + n * ST / 2;  A1 = A0 + n * LAR;
        plot(ax, [A0(1) A1(1) - n(1) * HL], [A0(2) A1(2) - n(2) * HL], '-', 'Color', CR, 'LineWidth', 6);
        hd = [A1, A1 - n * HL + tg * HW, A1 - n * HL - tg * HW];
        fill(ax, hd(1, :), hd(2, :), CR, 'EdgeColor', 'none');
    end
    axis(ax, 'equal');  xlim(ax, w.lx);  ylim(ax, w.lz);
    set(ax, 'XTick', XT, 'YTick', ZT, 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, ...
        'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
    yt = w.lz(1) - 0.064 * diff(w.lz);
    for xv = w.lx
        text(ax, xv, yt, num2str(xv), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
    end
    xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    colormap(ax, CMAP);  clim(ax, [clo chi]);
    if k == 2
        cb = colorbar(ax, 'Units', 'normalized');
        cb.Position = [(x0 + BOXW + 0.55) / WG, y0 / HG, 0.30 / WG, BOXW / HG];
        ax.Position = [x0 / WG, y0 / HG, BOXW / WG, BOXW / HG];
        cb.Limits = [clo chi];  cb.Ticks = ctk;  cb.TickLabels = ctl;  cb.LineWidth = LWBOX;  cb.FontSize = FS;  cb.FontWeight = 'bold';
        cb.Label.Interpreter = 'latex';  cb.Label.String = '$\Vert\mathbf{b}\Vert$ (mT)';  cb.Label.FontSize = FSLAB;
        % [ADDED 2026-12-13 user] title too far: MATLAB places it beyond the widest tick label (the long end labels);
        %   move it left by (widest end label - widest middle label) so it sits next to the middle labels
        drawnow;  tl = cb.TickLabels;  wt = zeros(numel(tl), 1);
        for it = 1:numel(tl)
            ht = text(ax, 0, 0, tl{it}, 'Units', 'inches', 'FontSize', FS, 'FontWeight', 'bold', 'Visible', 'off');
            e = ht.Extent;  wt(it) = e(3);  delete(ht);
        end
        cb.Label.Units = 'inches';  lp = cb.Label.Position;
        cb.Label.Position = [lp(1) - (max(wt([1 end])) - max(wt(2:end-1))), lp(2:end)];
    end
end
% [ADDED 2026-12-13 user] sub-figure labels (a) left / (b) right, centred under each frame (Times, as the thesis captions)
ax0 = axes(fig, 'Position', [0 0 1 1], 'Visible', 'off', 'XLim', [0 1], 'YLim', [0 1]);
for k = 1:2
    xc = ((k - 1) * (W + DCW) + AXPOS(1) * W + BOXW / 2) / WG;
    text(ax0, xc, 0.55 / HG, sprintf('(%c)', 'a' + k - 1), 'Units', 'normalized', 'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'middle', 'FontName', 'Times New Roman', 'FontSize', FSLAB);
end
fig.PaperUnits = 'inches';  fig.PaperSize = [WG HG];  fig.PaperPosition = [0 0 WG HG];
out = fullfile(OUTDIR, OUTNAME);  if ~isempty(getenv('SF_OUT')), out = getenv('SF_OUT'); end
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('colour bar labels %s\nwrote %s\n', strjoin(ctl, ' '), out);

% =====================================================================================
function v = trunc4_(x)
% truncate (not round) to 4 significant figures
    q = 10^(floor(log10(abs(x))) - 3);  v = fix(x / q) * q;
end

function [body, edg, oth] = pole_body_(c, geo, k)
% y = 0 section of pole k with the R40 um fillet (same construction as fig3_2_5_sensor_geom.m)
    xz = @(p) [p(1); p(3)];
    T  = xz(geo.tip(:, k)) * 1e3;  e2 = xz(geo.axis(:, k));  r0 = xz(geo.rad0(:, k));
    b  = geo.beta(k);  ev = geo.apex_off(k) * 1e3;
    rf = geo.r_tip(k) * 1e3;  Cf = T + rf * e2;  st = rf * (1 - sin(b));
    ph = linspace(0, pi/2 - b, 60);
    arc = Cf + rf * (-e2 * cos(ph) + r0 * sin(ph));
    ss  = linspace(st, 9, 500);
    gen = T + e2 .* ss + r0 .* ((ev + ss) * tan(b));
    edg = [arc, gen];
    if c.pole_is_lower(k), oth = T + e2 .* linspace(0, 9, 500);
    else, oth = [Cf + rf * (-e2 * cos(ph) - r0 * sin(ph)), T + e2 .* ss - r0 .* ((ev + ss) * tan(b))]; end
    body = [edg, fliplr(oth)];
end

function keep = thin_(u, v, in, r, seed, prio)
% Random-order greedy thinning (as fig2_2_6_charge_pos.m): keep a node only if every kept node is farther than r.
    if nargin < 6, prio = []; end
    rng(seed);  idx = find(in);  idx = idx(randperm(numel(idx)));
    idx = [prio(:); idx(~ismember(idx, prio))];                                % priority nodes first (always kept)
    keep = false(size(u));  cs = r;
    H = containers.Map('KeyType', 'char', 'ValueType', 'any');
    for i = idx(:)'
        cx = floor(u(i) / cs);  cz = floor(v(i) / cs);  ok = true;
        for dx = -1:1
            for dz = -1:1
                key = sprintf('%d_%d', cx + dx, cz + dz);
                if isKey(H, key)
                    L = H(key);
                    if any(hypot(u(L) - u(i), v(L) - v(i)) < r), ok = false; break; end
                end
            end
            if ~ok, break; end
        end
        if ok
            keep(i) = true;  key = sprintf('%d_%d', cx, cz);
            if isKey(H, key), H(key) = [H(key) i]; else, H(key) = i; end
        end
    end
end

function draw_arrows_(ax, A, w, HA, ANG, LW, CMAP, clo, chi)
% Equal-length arrows in box units, colour bins of ||b||, open heads (as fig2_2_6_charge_pos.m).
    sx = diff(w.lx);  sz = diff(w.lz);
    du = A.bx / sx;  dv = A.bz / sz;  n = hypot(du, dv);  du = du ./ n;  dv = dv ./ n;
    L = A.L;
    u0 = (A.x - w.lx(1)) / sx - 0.5 * L .* du;  v0 = (A.z - w.lz(1)) / sz - 0.5 * L .* dv;
    u1 = u0 + L .* du;  v1 = v0 + L .* dv;
    ca = cosd(ANG);  sa = sind(ANG);  h = HA * L;
    hu1 = u1 - h .* (ca * du - sa * dv);  hv1 = v1 - h .* (sa * du + ca * dv);
    hu2 = u1 - h .* (ca * du + sa * dv);  hv2 = v1 - h .* (-sa * du + ca * dv);
    X = @(uu) w.lx(1) + uu * sx;  Z = @(vv) w.lz(1) + vv * sz;
    ci = min(max(round((A.b - clo) / (chi - clo) * (size(CMAP, 1) - 1)) + 1, 1), size(CMAP, 1));
    for c = unique(ci)'
        s = find(ci == c);  N = nan(size(s));
        xs = [X(u0(s)) X(u1(s)) N X(hu1(s)) X(u1(s)) X(hu2(s)) N]';
        zs = [Z(v0(s)) Z(v1(s)) N Z(hv1(s)) Z(v1(s)) Z(hv2(s)) N]';
        plot(ax, xs(:), zs(:), '-', 'Color', CMAP(c, :), 'LineWidth', LW, 'Clipping', 'on');
    end
end

function [lo, hi, tk] = cbar_ticks_(lim)
% figure-style.md rule 14 (as fig2_2_6_charge_pos.m)
    q = min(1, 10^(floor(log10(lim(2))) - 2));
    lo = floor(lim(1) / q) * q;  hi = ceil(lim(2) / q) * q;
    best = inf;  s = NaN;
    for e = floor(log10(hi - lo)) - 1 : floor(log10(hi - lo)) + 1
        for m = [1 2 2.5 5]
            st = m * 10^e;  n = (hi - lo) / st;  dn = max([3 - n, n - 5, 0]);
            if dn < best, best = dn;  s = st; end
        end
    end
    mid = (ceil(lo / s) * s) : s : hi;  mid = mid(mid - lo >= s / 2 & hi - mid >= s / 2);
    tk = [lo, mid, hi];
end
