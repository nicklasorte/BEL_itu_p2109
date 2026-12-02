function dist = bel_p2109_distribution_rev1(f_mhz, theta_deg, building_type, opts)
%BEL_P2109_DISTRIBUTION_REV1 Full distribution of building entry loss.
%   dist = BEL_P2109_DISTRIBUTION_REV1(f_mhz, theta_deg, building_type)
%
%   Rec. ITU-R P.2109 gives loss as a function of the normal quantile z, and
%   the loss increases with z. The loss distribution therefore follows from
%   z ~ N(0,1) with no sampling:
%
%     CDF  p = Phi(z)
%     PDF  f_L = phi(z) / (dL/dz)
%
%   Inputs
%     f_mhz          A single frequency in MHz, 80 to 100000.
%     theta_deg      Elevation angle in degrees, a scalar. Default 0.
%     building_type  "traditional" (default) or "thermally_efficient".
%
%   Name-value arguments
%     z_max  Half-width of the z grid. Default 6, which covers all but about
%            2e-9 of the probability on each side.
%     n_z    Number of z grid points. Default 1201.
%
%   Output struct fields (nz is n_z)
%     f_mhz, theta_deg, building_type   The inputs.
%     z             nz-by-1 normal quantile grid.
%     p             nz-by-1 cumulative probability, p = Phi(z).
%     loss_db       nz-by-1 loss in dB at each grid point. This is the
%                   quantile function, so p versus loss_db is the CDF.
%     pdf_per_db    nz-by-1 probability density of the loss, per dB.
%     validated     nz-by-1 logical, true where 0.01 <= p <= 0.99, the range
%                   Rec. ITU-R P.2109 validated.
%     mean_db       Mean loss.
%     std_db        Standard deviation of the loss.
%     median_db     Loss at p = 0.5.
%     percentile_p  9-by-1 probabilities: 0.01 0.05 0.1 0.25 0.5 0.75 0.9 0.95 0.99.
%     percentile_db 9-by-1 loss at those probabilities.
%
%   Base MATLAB only: no toolbox is required.

arguments
    f_mhz (1,1) double {mustBeReal, mustBeInRange(f_mhz, 80, 100000)}
    theta_deg (1,1) double {mustBeInRange(theta_deg, -90, 90)} = 0
    building_type (1,1) string {mustBeMember(building_type, ["traditional", "thermally_efficient"])} = "traditional"
    opts.z_max (1,1) double {mustBePositive, mustBeFinite} = 6
    opts.n_z (1,1) double {mustBeInteger, mustBeGreaterThanOrEqual(opts.n_z, 3)} = 1201
end

z = linspace(-opts.z_max, opts.z_max, opts.n_z).';

[loss_db, terms] = bel_p2109_loss_z_rev1(f_mhz, z, theta_deg, building_type);

phi = exp(-0.5 .* z .^ 2) ./ sqrt(2 * pi);
p = 0.5 .* erfc(-z ./ sqrt(2));

% Weighted moments over the z grid. Dividing by the grid's own weight removes
% the small truncation at +/- z_max. Considered: mean and std on loss_db
% samples, which would need a draw; the z grid is exact and deterministic.
weight = trapz(z, phi);
mean_db = trapz(z, loss_db .* phi) ./ weight;
var_db = trapz(z, (loss_db - mean_db) .^ 2 .* phi) ./ weight;

pct_p = [0.01; 0.05; 0.1; 0.25; 0.5; 0.75; 0.9; 0.95; 0.99];
pct_z = -sqrt(2) .* erfcinv(2 .* pct_p);

dist = struct();
dist.f_mhz = f_mhz;
dist.theta_deg = theta_deg;
dist.building_type = building_type;
dist.z = z;
dist.p = p;
dist.loss_db = loss_db;
dist.pdf_per_db = phi ./ terms.dloss_dz;
dist.validated = (p >= 0.01) & (p <= 0.99);
dist.mean_db = mean_db;
dist.std_db = sqrt(var_db);
dist.median_db = bel_p2109_loss_z_rev1(f_mhz, 0, theta_deg, building_type);
dist.percentile_p = pct_p;
dist.percentile_db = bel_p2109_loss_z_rev1(f_mhz, pct_z, theta_deg, building_type);
end
