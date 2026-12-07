%% Task 2 - Digital PID controller design
% MSE 481: Industrial Control Systems
%
% Required cases:
%   1. Uncompensated unity-feedback loop with Kp = 1 and Ts = 0.05 s.
%   2. Ideal PID with Kp = 100, Ki = 200, Kd = 10.
%   3. Tustin conversion at all requested sampling periods.
%
% An additional filtered-PID case is included as a practical improvement.

clear;
clc;
close all;

projectRoot = fileparts(mfilename('fullpath'));
plotsDir = fullfile(projectRoot, 'plots');
if ~exist(plotsDir, 'dir')
    mkdir(plotsDir);
end

%% Plant model
J = 0.01;
b = 0.1;
K = 0.01;
R = 1;
L = 0.5;

G_s = tf(K, [J*L, J*R + b*L, b*R + K^2]);

%% Part A - Uncompensated closed loop, Kp = 1
TsNominal = 0.05;
G_z_nominal = c2d(G_s, TsNominal, 'zoh');
T_uncompensated = feedback(G_z_nominal, 1);

tUncompensated = 0:TsNominal:10;
[yUncompensated, tUncompensated] = ...
    step(T_uncompensated, tUncompensated);
yUncompensated = squeeze(yUncompensated);

yFinalUncompensated = dcgain(T_uncompensated);
infoUncompensated = stepinfo(yUncompensated, tUncompensated, ...
    yFinalUncompensated, 'SettlingTimeThreshold', 0.02);
essUncompensatedPct = abs(1 - yFinalUncompensated)*100;

fprintf('\nTASK 2 - DIGITAL PID CONTROLLER\n');
fprintf('===============================\n');
fprintf('\nUncompensated loop, Kp = 1, Ts = %.3f s\n', TsNominal);
if isstable(T_uncompensated)
    uncompensatedStabilityText = 'Yes';
else
    uncompensatedStabilityText = 'No';
end
fprintf('Stable:                  %s\n', uncompensatedStabilityText);
fprintf('Final value:             %.6f rad/s\n', yFinalUncompensated);
fprintf('Steady-state error:      %.3f %%\n', essUncompensatedPct);
fprintf('Settling time (2%%):      %.3f s\n', ...
    infoUncompensated.SettlingTime);
fprintf('Overshoot:               %.3f %%\n', ...
    infoUncompensated.Overshoot);

fig = figure('Color', 'w', 'Position', [100 100 1000 600]);
stairs(tUncompensated, yUncompensated, 'LineWidth', 2.2, ...
    'Color', [0.00 0.35 0.70]);
hold on;
plot(tUncompensated, ones(size(tUncompensated)), 'k--', ...
    'LineWidth', 1.5);
yline(yFinalUncompensated, ':', ...
    sprintf('Final value = %.4f', yFinalUncompensated), ...
    'LineWidth', 1.4, 'Color', [0.75 0.20 0.10]);
grid on;
xlim([0 10]);
xlabel('Time (s)');
ylabel('Motor speed (rad/s)');
title('Task 2: Uncompensated Discrete Closed-Loop Response');
legend('K_p = 1 response', '1 rad/s reference', ...
    'Location', 'southeast');
set(gca, 'FontSize', 12, 'LineWidth', 1);
exportgraphics(fig, fullfile(plotsDir, ...
    '02_Task2_Uncompensated_Response.png'), 'Resolution', 300);

%% Part B - Assigned ideal PID and Tustin conversion
Kp = 100;
Ki = 200;
Kd = 10;

% C(s) = Kp + Ki/s + Kd*s
C_s = tf([Kd, Kp, Ki], [1, 0]);
T_continuous_PID = feedback(C_s*G_s, 1);

continuousInfo = stepinfo(T_continuous_PID, ...
    'SettlingTimeThreshold', 0.02);
continuousEssPct = abs(1 - dcgain(T_continuous_PID))*100;

fprintf('\nContinuous-time PID benchmark\n');
if isstable(T_continuous_PID)
    continuousStabilityText = 'Yes';
else
    continuousStabilityText = 'No';
end
fprintf('Stable:                  %s\n', continuousStabilityText);
fprintf('Settling time (2%%):      %.3f s\n', continuousInfo.SettlingTime);
fprintf('Overshoot:               %.3f %%\n', continuousInfo.Overshoot);
fprintf('Steady-state error:      %.6f %%\n', continuousEssPct);

sampleTimes = [0.05, 0.01, 0.008, 0.005, 0.002, 0.001];
nCases = numel(sampleTimes);

stableFlag = false(nCases, 1);
spectralRadius = nan(nCases, 1);
dominantPoleReal = nan(nCases, 1);
dominantPoleImag = nan(nCases, 1);
yAt10Seconds = nan(nCases, 1);
maxAbsY = nan(nCases, 1);
closedLoopSystems = cell(nCases, 1);
timeVectors = cell(nCases, 1);
responseVectors = cell(nCases, 1);

for i = 1:nCases
    Ts = sampleTimes(i);
    G_z = c2d(G_s, Ts, 'zoh');
    C_z = exactTustinPID(C_s, Kp, Ki, Kd, Ts);
    T_z = feedback(C_z*G_z, 1);

    closedLoopSystems{i} = T_z;
    poles = pole(T_z);
    [spectralRadius(i), dominantIndex] = max(abs(poles));
    dominantPoleReal(i) = real(poles(dominantIndex));
    dominantPoleImag(i) = imag(poles(dominantIndex));
    stableFlag(i) = isstable(T_z);

    t = 0:Ts:10;
    [y, t] = step(T_z, t);
    y = squeeze(y);
    timeVectors{i} = t;
    responseVectors{i} = y;
    yAt10Seconds(i) = y(end);
    maxAbsY(i) = max(abs(y));

    fprintf('\nAssigned PID at Ts = %.4f s\n', Ts);
    if stableFlag(i)
        stabilityText = 'Yes';
    else
        stabilityText = 'No';
    end
    fprintf('Stable:                  %s\n', stabilityText);
    fprintf('Largest pole magnitude:  %.9f\n', spectralRadius(i));
    fprintf('Dominant pole:           %.9f %+.9fj\n', ...
        dominantPoleReal(i), dominantPoleImag(i));
    fprintf('Output at t = 10 s:      %.9g rad/s\n', yAt10Seconds(i));

    if stableFlag(i)
        finalValue = dcgain(T_z);
        info = stepinfo(y, t, finalValue, ...
            'SettlingTimeThreshold', 0.02);
        fprintf('Settling time (2%%):      %.3f s\n', info.SettlingTime);
        fprintf('Overshoot:               %.3f %%\n', info.Overshoot);
        fprintf('Steady-state error:      %.6f %%\n', ...
            abs(1 - finalValue)*100);
    else
        fprintf(['Performance metrics are not reported because the ' ...
            'closed loop is unstable.\n']);
    end
end

assignedResults = table(sampleTimes(:), stableFlag, spectralRadius, ...
    dominantPoleReal, dominantPoleImag, yAt10Seconds, maxAbsY, ...
    'VariableNames', {'Ts_s', 'Stable', 'MaxPoleMagnitude', ...
    'DominantPoleReal', 'DominantPoleImag', 'y_at_10s', ...
    'MaxAbsY_0_to_10s'});
writetable(assignedResults, fullfile(projectRoot, ...
    'Task_2_Assigned_PID_Results.csv'));

fig = figure('Color', 'w', 'Position', [80 40 1350 900]);
tiledlayout(3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for i = 1:nCases
    nexttile;
    t = timeVectors{i};
    y = responseVectors{i};
    stairs(t, y, 'LineWidth', 1.5, 'Color', [0.75 0.12 0.12]);
    hold on;
    plot(t, ones(size(t)), 'k--', 'LineWidth', 1.1);
    grid on;
    xlim([0 10]);
    xlabel('Time (s)');
    ylabel('\omega (rad/s)');
    title(sprintf('T_s = %.3g s', sampleTimes(i)));
    text(0.03, 0.90, sprintf('unstable: max|p| = %.6f', ...
        spectralRadius(i)), 'Units', 'normalized', ...
        'Color', [0.65 0.00 0.00], 'FontWeight', 'bold');
    set(gca, 'FontSize', 10, 'LineWidth', 0.9);
end
sgtitle(['Assigned Ideal PID: 10 s Discrete Step Responses ' ...
    '(K_p=100, K_i=200, K_d=10)']);
exportgraphics(fig, fullfile(plotsDir, ...
    '03_Task2_Assigned_PID_All_Sampling_Times.png'), ...
    'Resolution', 300);

%% Continuous benchmark versus the fastest sampled case
tContinuous = linspace(0, 2, 4001);
[yContinuous, tContinuous] = step(T_continuous_PID, tContinuous);
yContinuous = squeeze(yContinuous);

tFast = 0:sampleTimes(end):2;
[yFast, tFast] = step(closedLoopSystems{end}, tFast);
yFast = squeeze(yFast);

fig = figure('Color', 'w', 'Position', [100 100 1000 600]);
plot(tContinuous, yContinuous, 'LineWidth', 2.2, ...
    'Color', [0.00 0.35 0.70]);
hold on;
stairs(tFast, yFast, 'LineWidth', 1.5, ...
    'Color', [0.85 0.25 0.10]);
plot(tContinuous, ones(size(tContinuous)), 'k--', 'LineWidth', 1.2);
grid on;
xlim([0 2]);
ylim([0 1.08]);
xlabel('Time (s)');
ylabel('Motor speed (rad/s)');
title(['Continuous PID and Fast-Sampled PID: Short-Horizon ' ...
    'Comparison']);
legend('Continuous PID', 'Digital PID, T_s = 0.001 s', ...
    'Reference', 'Location', 'southeast');
text(0.03, 0.08, ...
    ['The digital curve looks accurate over 2 s, but its pole at ' ...
    sprintf('z = %.6f makes it formally unstable.', ...
    dominantPoleReal(end))], ...
    'Units', 'normalized', 'Color', [0.65 0.00 0.00]);
set(gca, 'FontSize', 12, 'LineWidth', 1);
exportgraphics(fig, fullfile(plotsDir, ...
    '04_Task2_Continuous_vs_Fast_Sampled_PID.png'), ...
    'Resolution', 300);

%% Part C - Practical improvement: add a derivative filter
% The ideal derivative creates a pole at z = -1 under Tustin conversion.
% A small derivative filter time constant makes the controller realizable.
Tf = 0.002;
C_filtered_s = tf([Kp*Tf + Kd, Kp + Ki*Tf, Ki], [Tf, 1, 0]);

filteredStable = false(nCases, 1);
filteredSpectralRadius = nan(nCases, 1);
filteredSettlingTime = nan(nCases, 1);
filteredOvershoot = nan(nCases, 1);
filteredEssPct = nan(nCases, 1);
filteredPass = false(nCases, 1);

colors = lines(nCases);
fig = figure('Color', 'w', 'Position', [100 100 1100 650]);
hold on;

for i = 1:nCases
    Ts = sampleTimes(i);
    G_z = c2d(G_s, Ts, 'zoh');
    C_filtered_z = c2d(C_filtered_s, Ts, 'tustin');
    T_filtered_z = feedback(C_filtered_z*G_z, 1);

    poles = pole(T_filtered_z);
    filteredSpectralRadius(i) = max(abs(poles));
    filteredStable(i) = isstable(T_filtered_z);

    t = 0:Ts:10;
    [y, t] = step(T_filtered_z, t);
    y = squeeze(y);

    finalValue = dcgain(T_filtered_z);
    info = stepinfo(y, t, finalValue, ...
        'SettlingTimeThreshold', 0.02);
    filteredSettlingTime(i) = info.SettlingTime;
    filteredOvershoot(i) = info.Overshoot;
    filteredEssPct(i) = abs(1 - finalValue)*100;
    filteredPass(i) = filteredStable(i) && ...
        filteredSettlingTime(i) < 2 && ...
        filteredOvershoot(i) < 5 && filteredEssPct(i) < 1;

    keep = t <= 2;
    stairs(t(keep), y(keep), 'LineWidth', 1.5, ...
        'Color', colors(i, :), ...
        'DisplayName', sprintf('T_s = %.3g s', Ts));
end

plot([0 2], [1 1], 'k--', 'LineWidth', 1.4, ...
    'DisplayName', '1 rad/s reference');
grid on;
xlim([0 2]);
ylim([0 1.08]);
xlabel('Time (s)');
ylabel('Motor speed (rad/s)');
title(sprintf(['Improved Filtered PID Responses ' ...
    '(K_p=100, K_i=200, K_d=10, T_f=%.3g s)'], Tf));
legend('Location', 'southeast');
set(gca, 'FontSize', 12, 'LineWidth', 1);
exportgraphics(fig, fullfile(plotsDir, ...
    '05_Task2_Filtered_PID_Improvement.png'), 'Resolution', 300);

filteredResults = table(sampleTimes(:), filteredStable, ...
    filteredSpectralRadius, filteredSettlingTime, ...
    filteredOvershoot, filteredEssPct, filteredPass, ...
    'VariableNames', {'Ts_s', 'Stable', 'MaxPoleMagnitude', ...
    'SettlingTime_s', 'Overshoot_pct', ...
    'SteadyStateError_pct', 'MeetsAllRequirements'});
writetable(filteredResults, fullfile(projectRoot, ...
    'Task_2_Filtered_PID_Results.csv'));

fprintf('\nFiltered PID improvement, Tf = %.4f s\n', Tf);
disp(filteredResults);
fprintf(['The filtered implementation is an improvement study; ' ...
    'the assigned ideal-PID results remain unchanged.\n\n']);

%% Local function
function C_z = exactTustinPID(C_s, Kp, Ki, Kd, Ts)
%EXACTTUSTINPID Convert an ideal PID using the required Tustin mapping.
% c2d supports the Tustin conversion of the improper ideal-PID transfer
% function in current MATLAB releases. The explicit formula is retained as
% a compatibility fallback.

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
