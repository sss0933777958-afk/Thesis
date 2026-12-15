% FIG2_1_9_EXIT_FACES  3-D view of the pole tips of Sec. 2.1.3 with the exit face used for the tip-flux integral
%   (red, bounded by the cut x = 0.032 mm drawn in dark red; no axis line, user 2026-12-02), 2 x 2 array (a)-(d):
%   (a) cylinder cone: spherical cap (x <= 0.032 mm);  (b) half cone: half cap;
%   (c) 45-deg slant plate: R40 knife-edge patch with x <= 0.032 mm (z 0 .. -0.032);
%   (d) flat plate, axis on the top edge (Flat_pole_block_z0): R40 strip z 0 .. -0.032 (user 2026-12-02).
%   Geometry: analytic profile of D:\Maxwell_sim\Single_pole\scripts\analytic_poles.py (tip sphere R 0.04 mm tangent to
%   r = A + B x at x = 0.032 mm); plates use the same r(x) as half width.  Maxwell frame (pole body +x) mirrored to the
%   thesis display frame (pole on -x, calibration points along +x), z measured from the calibration axis.
%   Output: thesis/figures/ch2/ch2-1/fig2-1-9_exit_faces.png
%   Style : FEM_sim .claude/rules/figure-style.md (FS 60, LWBOX 5, square panels, 3-D box rule 16, equal axes).

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
OUTDIR = fullfile(fileparts(fileparts(fileparts(HERE))), 'figures', 'ch2', 'ch2-1');

R = 0.04;  H = 0.032;  A = 0.032686;  B = 0.203302;     % [mm]
XM = 0.15;                                              % pole drawn up to 0.15 mm behind the tip
wfun = @(s) (s < H) .* sqrt(max(R^2 - (R - s).^2, 0)) + (s >= H) .* (A + B * s);   % half width at depth s

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  LWAX = 4;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];  CSTEEL = [0.78 0.79 0.82];
CCUT = [0.35 0.0 0.0];  LWCUT = 4;                      % boundary of the exit face (cut at x = 0.032 mm)
W = 14.5;  AXPOS = [0.22 0.16 0.58 0.68];
CW = W;  CAPH = 1.3;  CH = W + CAPH;
LIMX = [-0.15 0.05];  LIMY = [-0.1 0.1];
VIEW = [125 22];                                        % camera in front of the tip (+x display side)

cases = {'cone', 'half', 'slant', 'flat'};
fig = figure('Units', 'inches', 'Position', [1 1 2 * CW 2 * CH], 'Color', 'w', 'Visible', 'off');
for k = 1:4
    r = ceil(k / 2);  c = k - 2 * (r - 1);
    ax = axes(fig, 'Units', 'normalized', 'Position', [((c - 1) * CW + AXPOS(1) * W) / (2 * CW), ...
              ((2 - r) * CH + CAPH + AXPOS(2) * W) / (2 * CH), AXPOS(3) * W / (2 * CW), AXPOS(4) * W / (2 * CH)]);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
    switch cases{k}
        case {'cone', 'half'}
            limz = [-0.1 0.1];
            if strcmp(cases{k}, 'cone'), ph = linspace(0, 2 * pi, 121); else, ph = linspace(pi, 2 * pi, 61); end
            xs = [linspace(0, H, 40), linspace(H, XM, 30)];
            [Xg, Pg] = meshgrid(linspace(H, XM, 30), ph);  Rg = wfun(Xg);          % steel behind the cap only (no overlap)
            S = surf(ax, -Xg, Rg .* cos(Pg), Rg .* sin(Pg));  S.FaceColor = CSTEEL;  S.EdgeColor = 'none';
            [Xc, Pc] = meshgrid(linspace(0, H, 40), ph);  Rc = wfun(Xc);           % exit face: cap x <= H
            S = surf(ax, -Xc, Rc .* cos(Pc), Rc .* sin(Pc));  S.FaceColor = CR;  S.EdgeColor = 'none';
            plot3(ax, -H + 0 * ph, wfun(H) * cos(ph), wfun(H) * sin(ph), '-', 'Color', CCUT, 'LineWidth', LWCUT);   % cut x = H
            if strcmp(cases{k}, 'half')                                             % flat cut face z = 0
                [Xf, Tf] = meshgrid(xs, linspace(-1, 1, 41));
                S = surf(ax, -Xf, Tf .* wfun(Xf), 0 * Xf);  S.FaceColor = CSTEEL;  S.EdgeColor = 'none';
            end
        case {'slant', 'flat'}
            limz = [-0.15 0.05];  zb = limz(1);
            sh = strcmp(cases{k}, 'slant');                                         % shear: local tip at x = -z
            tq = [linspace(0, 0.3, 40), linspace(0.3, 1, 30)];                     % s fraction, dense near the tip
            [Tg, Zg] = meshgrid(tq, linspace(zb, -H, 40));                         % below the exit patch: whole edge
            Sg = Tg .* (XM + sh * Zg);                                              % s_max: stay inside x >= -XM
            ss = [linspace(0, H, 40), linspace(H, XM, 30)];
            % beside the exit patch (z >= -H): from the patch boundary s = s0(z) to the end (no overlap with red)
            [Tb, Zb] = meshgrid(linspace(0, 1, 60), linspace(-H, 0, 30));
            if sh, S0 = H + Zb; else, S0 = H + 0 * Zb; end
            Sb = S0 + Tb .* (XM + sh * Zb - S0);
            for sg = [-1 1]                                                         % knife / edge surface + flanks
                S = surf(ax, -(Sg - sh * Zg), sg * wfun(Sg), Zg);  S.FaceColor = CSTEEL;  S.EdgeColor = 'none';
                S = surf(ax, -(Sb - sh * Zb), sg * wfun(Sb), Zb);  S.FaceColor = CSTEEL;  S.EdgeColor = 'none';
            end
            [Xt, Tt] = meshgrid(ss, linspace(-1, 1, 41));                          % top face z = 0
            S = surf(ax, -Xt, Tt .* wfun(Xt), 0 * Xt);  S.FaceColor = CSTEEL;  S.EdgeColor = 'none';
            zz = linspace(-H, 0, 40);  tt = linspace(0, 1, 40);  [Tz, Zz] = meshgrid(tt, zz);
            if sh, Sz = Tz .* (H + Zz); else, Sz = Tz * H; end                     % exit patch: x <= H, z >= -H
            for sg = [-1 1]
                S = surf(ax, -(Sz - sh * Zz), sg * wfun(Sz), Zz);  S.FaceColor = CR;  S.EdgeColor = 'none';
                if sh, plot3(ax, -H + 0 * zz, sg * wfun(H + zz), zz, '-', 'Color', CCUT, 'LineWidth', LWCUT);   % cut x = H (slant)
                else,  plot3(ax, [-H -H], sg * wfun(H) * [1 1], [-H 0], '-', 'Color', CCUT, 'LineWidth', LWCUT);  end
            end
            if ~sh, plot3(ax, -(H * (1 - cos(linspace(-1.3694, 1.3694, 60)))) * 0 - (R - R * cos(linspace(-1.3694, 1.3694, 60))), ...
                          R * sin(linspace(-1.3694, 1.3694, 60)), -H + 0 * linspace(0, 1, 60), '-', 'Color', CCUT, 'LineWidth', LWCUT); end   % lower edge z = -H (flat)
    end
    lighting(ax, 'gouraud');  material(ax, 'dull');  view(ax, VIEW);  camlight(ax, 'headlight');
    xlim(ax, LIMX);  ylim(ax, LIMY);  zlim(ax, limz);  daspect(ax, [1 1 1]);
    box(ax, 'off');  grid(ax, 'off');  ax.Clipping = 'off';    % figure-style 3-D rule; plates are cut in the data
    % ticks: three interior ticks at the quarter points of each 0.2 mm side, ends unlabelled (as Paper_figures
    % plot_sphere_lattice_3d.m: odd count, no corner crowding); labels in um so no two-decimal numbers (rule 8)
    tq = @(L) L(1) + diff(L) * (1:3) / 4;
    tl = @(t) arrayfun(@(v) sprintf('%d', round(v * 1e3)), t, 'UniformOutput', false);
    set(ax, 'XTick', tq(LIMX), 'YTick', tq(LIMY), 'ZTick', tq(limz), ...
        'XTickLabel', tl(tq(LIMX)), 'YTickLabel', tl(tq(LIMY)), 'ZTickLabel', tl(tq(limz)), 'FontSize', FS, ...
        'FontWeight', 'bold', 'LineWidth', LWBOX, 'TickLength', [0.025 0.025], ...
        'XTickLabelRotation', 0, 'YTickLabelRotation', 0, 'ZTickLabelRotation', 0);
    xlabel(ax, '$x$ ($\mu$m)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, '$y$ ($\mu$m)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    zlabel(ax, '$z$ ($\mu$m)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    draw_box_(ax, [LIMX; LIMY; limz], LWBOX);
    annotation(fig, 'textbox', [((c - 1) * CW) / (2 * CW), ((2 - r) * CH + 0.15) / (2 * CH), CW / (2 * CW), CAPH / (2 * CH)], ...
        'String', ['(' char('a' + k - 1) ')'], 'Interpreter', 'latex', 'FontSize', FSLAB, 'EdgeColor', 'none', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
end
fig.PaperUnits = 'inches';  fig.PaperSize = [2 * CW 2 * CH];  fig.PaperPosition = [0 0 2 * CW 2 * CH];
out = fullfile(OUTDIR, 'fig2-1-9_exit_faces.png');
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('wrote %s\n', out);

% =====================================================================================
function draw_box_(ax, L, lw)
% figure-style.md rule 16: draw 9 of the 12 box edges, leaving out the 3 that meet at the corner nearest the camera.
    [X, Y, Z] = ndgrid(L(1, :), L(2, :), L(3, :));  P = [X(:) Y(:) Z(:)];
    cp = campos(ax);  sc = diff(L, 1, 2)';
    [~, near] = min(sum(((P - cp) ./ sc).^2, 2));
    for i = 1:8
        for j = i + 1:8
            if nnz(P(i, :) ~= P(j, :)) == 1 && i ~= near && j ~= near
                plot3(ax, P([i j], 1), P([i j], 2), P([i j], 3), 'k-', 'LineWidth', lw);
            end
        end
    end
end







