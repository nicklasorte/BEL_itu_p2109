function fig = bel_p2109_map_rev1(opts)
%BEL_P2109_MAP_REV1 Map building entry loss from Rec. ITU-R P.2109.
%   fig = BEL_P2109_MAP_REV1() draws a 2-by-2 figure. Each row is a building
%   type (traditional, thermally-efficient). The left column maps loss over
%   frequency and elevation angle at a fixed probability. The right column
%   maps loss over frequency and probability at a fixed elevation angle.
%   All four panels share one color scale. Frequency runs from 80 MHz to
%   100 GHz.
%
%   Name-value arguments
%     p_fixed      Probability for the left column. Default 0.5.
%     theta_fixed  Elevation angle in degrees for the right column. Default 0.
%     png_path     If not empty, save the figure to this PNG file.
%     visible      "on" (default) or "off".

arguments
    opts.p_fixed (1,1) double {mustBeGreaterThan(opts.p_fixed, 0), mustBeLessThan(opts.p_fixed, 1)} = 0.5
    opts.theta_fixed (1,1) double {mustBeInRange(opts.theta_fixed, -90, 90)} = 0
    opts.png_path (1,1) string = ""
    opts.visible (1,1) string {mustBeMember(opts.visible, ["on", "off"])} = "on"
end

f_mhz = min(max(logspace(log10(80), 5, 200), 80), 100000);   % 1-by-200, the range of the Rec.
theta_deg = linspace(0, 90, 91).';       % 91-by-1
prob = linspace(0.01, 0.99, 99).';       % 99-by-1, the validated range
types = ["traditional", "thermally_efficient"];

% The core function takes a vector of frequencies; the public function takes one.
z_fixed = -sqrt(2) * erfcinv(2 * opts.p_fixed);
z_prob = -sqrt(2) .* erfcinv(2 .* prob);

% Compute all four grids first so the panels share one color scale.
loss_theta = cell(1, 2);
loss_prob = cell(1, 2);
for k = 1:2
    loss_theta{k} = bel_p2109_loss_z_rev1(f_mhz, z_fixed, theta_deg, types(k));
    loss_prob{k} = bel_p2109_loss_z_rev1(f_mhz, z_prob, opts.theta_fixed, types(k));
end
all_loss = [loss_theta, loss_prob];
clim_db = [min(cellfun(@(a) min(a, [], "all"), all_loss)), ...
           max(cellfun(@(a) max(a, [], "all"), all_loss))];
levels = linspace(clim_db(1), clim_db(2), 21);

fig = figure(Visible=opts.visible, Position=[100 100 1100 800]);
tl = tiledlayout(fig, 2, 2, TileSpacing="compact", Padding="compact");
title(tl, "Building entry loss, Rec. ITU-R P.2109");

for k = 1:2
    label = replace(types(k), "_", "-");

    ax = nexttile(tl);
    contourf(ax, f_mhz, theta_deg, loss_theta{k}, levels, "LineStyle", "none");
    ax.XScale = "log";
    clim(ax, clim_db);
    xlabel(ax, "Frequency (MHz)");
    ylabel(ax, "Elevation angle (deg)");
    title(ax, compose("%s, P = %.2f", label, opts.p_fixed));

    ax = nexttile(tl);
    contourf(ax, f_mhz, prob, loss_prob{k}, levels, "LineStyle", "none");
    ax.XScale = "log";
    clim(ax, clim_db);
    xlabel(ax, "Frequency (MHz)");
    ylabel(ax, "Probability loss is not exceeded");
    title(ax, compose("%s, elevation %g deg", label, opts.theta_fixed));
end

cb = colorbar(ax);
cb.Layout.Tile = "east";
cb.Label.String = "Building entry loss (dB)";

if opts.png_path ~= ""
    exportgraphics(fig, opts.png_path, Resolution=200);
end
end
