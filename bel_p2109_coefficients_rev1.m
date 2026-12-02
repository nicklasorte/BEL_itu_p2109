function coeff = bel_p2109_coefficients_rev1(building_type)
%BEL_P2109_COEFFICIENTS_REV1 Table 1 coefficients of Rec. ITU-R P.2109.
%   coeff = BEL_P2109_COEFFICIENTS_REV1(building_type) returns a struct with
%   the fields r, s, t (horizontal-path median loss), u, v (sigma1),
%   w, x (mu2), and y, z (sigma2).
%
%   building_type is "traditional" or "thermally_efficient".
%
%   Source: Rec. ITU-R P.2109-2 (08/2023), Annex 1, Table 1. The P.2109-1
%   table has the same values.

arguments
    building_type (1,1) string {mustBeMember(building_type, ["traditional", "thermally_efficient"])}
end

switch building_type
    case "traditional"
        vals = [12.64 3.72 0.96 9.6 2.0 9.1 -3.0 4.5 -2.0];
    case "thermally_efficient"
        vals = [28.19 -3.00 8.48 13.5 3.8 27.8 -2.9 9.4 -2.1];
end

% Considered: table or containers.Map. A struct is enough for one fixed row.
coeff = cell2struct(num2cell(vals(:)), {'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z'}, 1);
end
