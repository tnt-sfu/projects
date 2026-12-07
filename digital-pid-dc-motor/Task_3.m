%% Task 3 - Stability analysis and root locus
% MSE 481: Industrial Control Systems
% This script plots the z-plane root locus of the assigned digital PID
% system and compares it with the filtered-PID improvement.

clear;
clc;
close all;

projectRoot = fileparts(mfilename('fullpath'));
plotsDir = fullfile(projectRoot, 'plots');
if ~exist(plotsDir, 'dir')
    mkdir(plotsDir);
end

%% Plant and controller data
J = 0.01;
b = 0.1;
K = 0.01;
R = 1;
L = 0.5;

Kp = 100;
Ki = 200;
Kd = 10;
Tf = 0.002;
TsRootLocus = 0.05;

G_s = tf(K, [J*L, J*R + b*L, b*R + K^2]);
G_z = c2d(G_s, TsRootLocus, 'zoh');

C_s = tf([Kd, Kp, Ki], [1, 0]);
C_z = exactTustinPID(C_s, Kp, Ki, Kd, TsRootLocus);
L_assigned = C_z*G_z;
T_assigned = feedback(L_assigned, 1);

C_filtered_s = tf([Kp*Tf + Kd, Kp + Ki*Tf, Ki], [Tf, 1, 0]);
C_filtered_z = c2d(C_filtered_s, TsRootLocus, 'tustin');
L_filtered = C_filtered_z*G_z;
T_filtered = feedback(L_filtered, 1);

%% Root-locus comparison
fig = figure('Color', 'w', 'Position', [60 80 1400 620]);
tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
rlocus(L_assigned);
hold on;
plotUnitCircle();
pAssigned = pole(T_assigned);
plot(real(pAssigned), imag(pAssigned), 'rx', ...
    'MarkerSize', 11, 'LineWidth', 2.2);
axis equal;
xlim([-1.55 1.15]);
ylim([-1.20 1.20]);
grid on;
xlabel('Real axis');
ylabel('Imaginary axis');
title('Assigned Ideal PID');
text(0.03, 0.05, sprintf('Nominal max|p| = %.6f (unstable)', ...
    max(abs(pAssigned))), 'Units', 'normalized', ...
    'Color', [0.70 0.00 0.00], 'FontWeight', 'bold');
set(gca, 'FontSize', 11, 'LineWidth', 1);

nexttile;
rlocus(L_filtered);
hold on;
plotUnitCircle();
pFiltered = pole(T_filtered);
plot(real(pFiltered), imag(pFiltered), 'rx', ...
    'MarkerSize', 11, 'LineWidth', 2.2);
axis equal;
xlim([-1.55 1.15]);
ylim([-1.20 1.20]);
grid on;
xlabel('Real axis');
ylabel('Imaginary axis');
title(sprintf('Filtered PID, T_f = %.3g s', Tf));
text(0.03, 0.05, sprintf('Nominal max|p| = %.6f (stable)', ...
    max(abs(pFiltered))), 'Units', 'normalized', ...
    'Color', [0.00 0.45 0.15], 'FontWeight', 'bold');
set(gca, 'FontSize', 11, 'LineWidth', 1);

sgtitle(sprintf(['Task 3: Digital Root Locus at T_s = %.3f s ' ...
    '(red x = nominal closed-loop poles)'], TsRootLocus));
exportgraphics(fig, fullfile(plotsDir, ...
    '06_Task3_Root_Locus.png'), 'Resolution', 300);

%% Stability versus sampling period
sampleTimes = [0.05, 0.01, 0.008, 0.005, 0.002, 0.001];
nCases = numel(sampleTimes);
assignedRadius = nan(nCases, 1);
filteredRadius = nan(nCases, 1);
assignedStable = false(nCases, 1);
filteredStable = false(nCases, 1);

for i = 1:nCases
    Ts = sampleTimes(i);
    G_z_i = c2d(G_s, Ts, 'zoh');

    C_z_i = exactTustinPID(C_s, Kp, Ki, Kd, Ts);
    T_z_i = feedback(C_z_i*G_z_i, 1);
    assignedRadius(i) = max(abs(pole(T_z_i)));
    assignedStable(i) = isstable(T_z_i);

    C_filtered_z_i = c2d(C_filtered_s, Ts, 'tustin');
    T_filtered_z_i = feedback(C_filtered_z_i*G_z_i, 1);
    filteredRadius(i) = max(abs(pole(T_filtered_z_i)));
    filteredStable(i) = isstable(T_filtered_z_i);
end

stabilitySummary = table(sampleTimes(:), assignedStable, assignedRadius, ...
    filteredStable, filteredRadius, ...
    'VariableNames', {'Ts_s', 'AssignedPIDStable', ...
    'AssignedPIDMaxPoleMagnitude', 'FilteredPIDStable', ...
    'FilteredPIDMaxPoleMagnitude'});
writetable(stabilitySummary, fullfile(projectRoot, ...
    'Task_3_Stability_Results.csv'));

fig = figure('Color', 'w', 'Position', [100 100 1000 600]);
semilogx(sampleTimes, assignedRadius, '-o', 'LineWidth', 2.0, ...
    'MarkerSize', 7, 'Color', [0.75 0.12 0.12]);
hold on;
semilogx(sampleTimes, filteredRadius, '-s', 'LineWidth', 2.0, ...
    'MarkerSize', 7, 'Color', [0.00 0.45 0.20]);
yline(1, 'k--', 'Unit-circle stability boundary', ...
    'LineWidth', 1.4);
grid on;
xlabel('Sampling period T_s (s)');
ylabel('Largest closed-loop pole magnitude');
title('Closed-Loop Stability versus Sampling Period');
legend('Assigned ideal PID', 'Filtered PID improvement', ...
    'Location', 'northwest');
set(gca, 'FontSize', 12, 'LineWidth', 1);
exportgraphics(fig, fullfile(plotsDir, ...
    '07_Task3_Pole_Magnitude_vs_Sampling.png'), ...
    'Resolution', 300);

fprintf('\nTASK 3 - STABILITY ANALYSIS\n');
fprintf('===========================\n');
disp(stabilitySummary);
fprintf(['The assigned Tustin PID has a branch that leaves z = -1 ' ...
    'toward the exterior of the unit circle.\n']);
fprintf(['Reducing Ts moves the unstable pole closer to the unit ' ...
    'circle but does not move it inside for the tested cases.\n']);
fprintf(['Adding the derivative filter moves the high-frequency ' ...
    'controller pole inside the unit circle and stabilizes the tested ' ...
    'closed loops.\n\n']);

%% Local functions
function C_z = exactTustinPID(C_s, Kp, Ki, Kd, Ts)
    try
        C_z = c2d(C_s, Ts, 'tustin');
    catch conversionError
        warning(['Direct c2d conversion failed (%s). Using the exact ' ...
            'bilinear coefficients instead.'], conversionError.message);
        b0 = Kp + Ki*Ts/2 + 2*Kd/Ts;
        b1 = Ki*Ts - 4*Kd/Ts;
        b2 = -Kp + Ki*Ts/2 + 2*Kd/Ts;
        C_z = tf([b0, b1, b2], [1, 0, -1], Ts, ...
            'Variable', 'z^-1');
    end
end

function plotUnitCircle()
    theta = linspace(0, 2*pi, 800);
    plot(cos(theta), sin(theta), 'k--', 'LineWidth', 1.3);
end

