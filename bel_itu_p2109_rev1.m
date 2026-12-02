function [loss_db, terms] = bel_itu_p2109_rev1(f_mhz, p, theta_deg, building_type)
%BEL_ITU_P2109_REV1 Building entry loss from Rec. ITU-R P.2109.
%   loss_db = BEL_ITU_P2109_REV1(f_mhz, p, theta_deg, building_type)
%
%   Returns the building entry loss in dB that is not exceeded with
%   probability p (Eq. 1 of Rec. ITU-R P.2109-2):
%
%     L = 10*log10(10^(0.1*A) + 10^(0.1*B) + 10^(0.1*C))
%     A = F^-1(p)*sigma1 + mu1
%     B = F^-1(p)*sigma2 + mu2
%     C = -3.0 dB
%
%   F^-1 is the inverse cumulative normal distribution.
%
%   Inputs
%     f_mhz          A single frequency in MHz, 80 to 100000.
%     p              Probability that the loss is not exceeded, 0 < p < 1.
%                    Rec. ITU-R P.2109 validated the model for 0.01 to 0.99.
%     theta_deg      Elevation angle at the facade in degrees, -90 to 90.
%                    Default 0 (horizontal path).
%     building_type  "traditional" (default) or "thermally_efficient".
%
%   p and theta_deg combine by implicit expansion. For example, an M-by-1 p
%   and a 1-by-N theta_deg return an M-by-N result.
%
%   Outputs
%     loss_db  Building entry loss in dB.
%     terms    Struct, built only when requested. See bel_p2109_loss_z_rev1.
%
%   For the full distribution of loss, use bel_p2109_distribution_rev1. To
%   evaluate many frequencies in one call, use bel_p2109_loss_z_rev1.
%   Base MATLAB only: no toolbox is required.

arguments
    f_mhz (1,1) double {mustBeReal, mustBeInRange(f_mhz, 80, 100000)}
    p {mustBeNumeric, mustBeReal, mustBeGreaterThan(p, 0), mustBeLessThan(p, 1)}
    theta_deg {mustBeNumeric, mustBeReal, mustBeInRange(theta_deg, -90, 90)} = 0
    building_type (1,1) string {mustBeMember(building_type, ["traditional", "thermally_efficient"])} = "traditional"
end

% F^-1(p) = -sqrt(2)*erfcinv(2p), the standard normal quantile.
% Considered: norminv (Statistics and Machine Learning Toolbox). erfcinv is
% base MATLAB and agrees with it to about 1e-15.
z = -sqrt(2) .* erfcinv(2 .* p);

if nargout > 1
    [loss_db, terms] = bel_p2109_loss_z_rev1(f_mhz, z, theta_deg, building_type);
else
    loss_db = bel_p2109_loss_z_rev1(f_mhz, z, theta_deg, building_type);
end
end
