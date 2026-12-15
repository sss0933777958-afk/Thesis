%% fig3_2_10_d_start.m -- start point of the sensor offset d (pole-tip meridian section)
%  [ADDED 2026-12-13 thesis user] Shows where d is measured from in FEM_sim pole_sensor_geometry.m
%  and Maxwell add_sens_rings.py: the "red point" = cone generatrix extended to the tip's axial
%  position (axial 0), radius R(0) = e_v*tan(beta), e_v = r_f/sin(beta) - r_f.
%  The fillet/cone tangent point lies (r_f - r_f*sin(beta))/cos(beta) further along the generatrix.
%  Geometry: lower pole (beta = 11.4916 deg, CAD tan(beta) = 0.20330), fillet r_f = 40 um.
%  Output: thesis/figures/ch3/ch3-2/fig3-2-10_d_start.png

OUTDIR = fullfile(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))), 'figures', 'ch3', 'ch3-2');
FS = 60;  FSLEG = 45;  FSLAB = FS;  FSTXT = 40;
LWBOX = 5.0;  LW = 5;  MS = 26;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];  CG = [0.80 0.80 0.80];

% ---- geometry [um] (s = axial distance from tip, r = radius) ----
rf  = 40;                         % fillet radius
tb  = 0.20330;  bet = atan(tb);   % lower-pole half cone angle
ev  = rf/sin(bet) - rf;           % virtual apex offset in front of the tip
s_t = rf - rf*sin(bet);           % tangent point (axial)
r_t = rf*cos(bet);                % tangent point (radius)
r_0 = ev*tb;                      % red point radius at s = 0
L_t = s_t/cos(bet);               % red point -> tangent point along the generatrix
fprintf('tangent point s = %.2f um, r = %.2f um; red point r = %.2f um; red->tangent along generatrix = %.2f um\n', ...
        s_t, r_t, r_0, L_t);

SMAX = 120;
ph   = linspace(pi, pi/2 + bet, 200);              % fillet arc from the tip (s = 0) to the tangent point
sa   = rf + rf*cos(ph);   ra = rf*sin(ph);
sc   = [s_t, SMAX];       rc = (ev + sc)*tb;       % real cone
s_up = [sa, sc(2)];       r_up = [ra, rc(2)];

fig = figure('Units','inches','Position',[1 1 14.5 14.5],'Color','w');
ax  = axes(fig,'Position',[0.20 0.17 0.72 0.72]);  ax.Toolbar = [];  disableDefaultInteractivity(ax);
hold(ax,'on');
fill(ax, [s_up, fliplr(s_up)], [r_up, -fliplr(r_up)], CG, 'EdgeColor','k', 'LineWidth', 3);   % pole (both sides)
plot(ax, [-40 SMAX], [0 0], 'k-.', 'LineWidth', 2);                                         % pole axis
plot(ax, [0 0], [-80 80], 'k:', 'LineWidth', 3);                                             % tip axial plane
plot(ax, [0 s_t], [r_0 r_t], '--', 'Color', CR, 'LineWidth', LW);                            % extended generatrix
% d measured along the generatrix from the red point
dL = 95;  pe = [0 r_0] + dL*[cos(bet) sin(bet)];  off = 9*[-sin(bet) cos(bet)];
quiver(ax, off(1), r_0+off(2), pe(1)-0, pe(2)-r_0, 0, 'Color', CB, 'LineWidth', LW, 'MaxHeadSize', 0.15);
text(ax, pe(1)/2 + off(1)*2.3, (r_0+pe(2))/2 + off(2)*2.3, '{\itd}', 'FontSize', FSLEG, 'FontWeight','bold', 'Color', CB);
h1 = plot(ax, 0,   r_0, 'o', 'MarkerSize', MS, 'MarkerFaceColor', CR, 'MarkerEdgeColor', CR);
h2 = plot(ax, s_t, r_t, 's', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB);
text(ax, -36, -60, 'Tip', 'FontSize', FSTXT, 'FontWeight','bold');
lg = legend(ax, [h1 h2], {'Start of {\itd}', 'Tangent point'}, 'Location','southeast', 'FontSize', FSLEG);
lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];

axis(ax,'equal');  xlim(ax,[-40 120]);  ylim(ax,[-80 80]);
ax.XTick = [0 40 80];  ax.YTick = [-40 0 40];
ax.FontSize = FS;  ax.FontWeight = 'bold';  ax.LineWidth = LWBOX;  box(ax,'on');  ax.Layer = 'top';
text(ax, -40, -80, '-40', 'FontSize', FS, 'FontWeight','bold', 'HorizontalAlignment','center', 'VerticalAlignment','top');
text(ax, 120, -80, '120', 'FontSize', FS, 'FontWeight','bold', 'HorizontalAlignment','center', 'VerticalAlignment','top');
xlabel(ax, 'Axial distance from tip ($\mu$m)', 'Interpreter','latex', 'FontSize', FSLAB);
ylabel(ax, 'Radius ($\mu$m)', 'Interpreter','latex', 'FontSize', FSLAB);

set(fig, 'PaperUnits','inches', 'PaperPosition',[0 0 14.5 14.5], 'PaperSize',[14.5 14.5]);
print(fig, fullfile(OUTDIR, 'fig3-2-10_d_start.png'), '-dpng', '-r150');
close(fig);
