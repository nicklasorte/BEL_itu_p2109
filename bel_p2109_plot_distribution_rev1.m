function fig = bel_p2109_plot_distribution_rev1(dist, opts)
%BEL_P2109_PLOT_DISTRIBUTION_REV1 Plot the CDF and PDF of building entry loss.
%   fig = BEL_P2109_PLOT_DISTRIBUTION_REV1(dist) draws two panels from the
%   struct that bel_p2109_distribution_rev1 returns. The left panel is the
%   CDF and the right panel is the PDF. The dashed lines on the CDF mark the
%   validated range, 0.01 to 0.99.
%
%   Name-value arguments
%     png_path  If not empty, save the figure to this PNG file.
%     visible   "on" (default) or "off".

arguments
    dist (1,1) struct
    opts.png_path (1,1) string = ""
    opts.visible (1,1) string {mustBeMember(opts.visible, ["on", "off"])} = "on"
end

required = ["f_mhz", "theta_deg", "building_type", "p", "loss_db", "pdf_per_db"];
missing = required(~isfield(dist, required));
if ~isempty(missing)
    error("bel_p2109:badDistribution", "dist is missing field(s): %s", strjoin(missing, ", "));
end

% Limit the x axis to 0.1% to 99.9% so the far tails don't flatten the lines.
keep = (dist.p >= 1e-3) & (dist.p <= 1 - 1e-3);
x_lim = [min(dist.loss_db(keep)), max(dist.loss_db(keep))];

fig = figure(Visible=opts.visible, Position=[100 100 1100 450]);
tl = tiledlayout(fig, 1, 2, TileSpacing="compact", Padding="compact");
title(tl, compose("Building entry loss distribution, %s, %g MHz, elevation %g deg", ...
    replace(dist.building_type, "_", "-"), dist.f_mhz, dist.theta_deg));

ax = nexttile(tl);
plot(ax, dist.loss_db, dist.p, LineWidth=1.5);
yline(ax, [0.01 0.99], "--", Color=[0.5 0.5 0.5]);
xlim(ax, x_lim);
ylim(ax, [0 1]);
grid(ax, "on");
xlabel(ax, "Building entry loss (dB)");
ylabel(ax, "Probability loss is not exceeded");
title(ax, "CDF");

ax = nexttile(tl);
plot(ax, dist.loss_db, dist.pdf_per_db, LineWidth=1.5);
xlim(ax, x_lim);
grid(ax, "on");
xlabel(ax, "Building entry loss (dB)");
ylabel(ax, "Probability density (per dB)");
title(ax, "PDF");

if opts.png_path ~= ""
    exportgraphics(fig, opts.png_path, Resolution=200);
end
end
