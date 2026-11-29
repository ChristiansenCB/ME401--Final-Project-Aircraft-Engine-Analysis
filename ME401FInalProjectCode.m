
%% ME 401 FINAL PROJECT
% Thermodynamic Analysis and Optimization of Aircraft Engines
% for High-Altitude Sustained Flight
%
% Engine altitude and fuel consumption models are illustrative.
% Ideal cycle efficiencies do not represent actual engine efficiencies.

clear;
clc;
close all;

%% 1. USER INPUTS

selectedAltitude_ft = 15000;

altitude_ft = (0:500:60000)';

% Air properties
R = 287.05;
cp = 1004.5;
cv = cp - R;
gamma = cp/cv;

% Default thermodynamic parameters
compressionRatio = 9;
pressureRatio = 9;
dualCVFraction = 0.50;

% Common heat input for cycle comparison
qInput = 1200e3;             % J/kg

% Parameter sweep ranges
compressionSweep = 5:0.5:16;
pressureSweep = 2:0.5:25;
temperatureSweep = 1200:100:2600;

% Validate inputs
assert(selectedAltitude_ft >= 0 && ...
       selectedAltitude_ft <= 60000, ...
       'Selected altitude must be between 0 and 60000 ft.');

assert(compressionRatio > 1);
assert(pressureRatio > 1);
assert(qInput > 0);
assert(dualCVFraction > 0 && dualCVFraction < 1);

%% 2. INTERNATIONAL STANDARD ATMOSPHERE

[T, P, rho] = atmosphereISA(altitude_ft,R);

[T_selected,P_selected,rho_selected] = ...
    atmosphereISA(selectedAltitude_ft,R);

fprintf('\n========================================\n');
fprintf('ME 401 AIRCRAFT ENGINE ALTITUDE ANALYSIS\n');
fprintf('========================================\n');

fprintf('\nSelected altitude: %.0f ft\n', ...
    selectedAltitude_ft);

fprintf('Temperature: %.2f K\n',T_selected);
fprintf('Temperature: %.2f C\n',T_selected-273.15);
fprintf('Pressure: %.2f kPa\n',P_selected/1000);
fprintf('Density: %.4f kg/m^3\n',rho_selected);

%% 3. IDEAL THERMODYNAMIC CYCLE COMPARISON

% All cycles use the same initial temperature and heat input.

[etaOtto,wOtto,TmaxOtto] = ...
    ottoCycle(T_selected,compressionRatio,qInput,cv,gamma);

[etaDiesel,wDiesel,TmaxDiesel,cutoffRatio] = ...
    dieselCycle(T_selected,compressionRatio,qInput,cp,cv,gamma);

[etaDual,wDual,TmaxDual,alphaDual,cutoffDual] = ...
    dualCycle(T_selected,compressionRatio,qInput, ...
    dualCVFraction,cp,cv,gamma);

[etaBrayton,wBrayton,TmaxBrayton] = ...
    braytonCycle(T_selected,pressureRatio,qInput,cp,gamma);

cycleNames = {'Otto';'Diesel';'Dual';'Brayton'};

cycleEfficiency = 100*[etaOtto;etaDiesel;etaDual;etaBrayton];

cycleWork = [wOtto;wDiesel;wDual;wBrayton]/1000;

cycleMaxTemperature = ...
    [TmaxOtto;TmaxDiesel;TmaxDual;TmaxBrayton];

cycleTable = table(cycleNames,cycleEfficiency, ...
    cycleWork,cycleMaxTemperature, ...
    'VariableNames',{'Cycle','IdealEfficiency_pct', ...
    'NetWork_kJ_kg','PeakTemperature_K'});

fprintf('\nIDEAL THERMODYNAMIC CYCLE RESULTS\n');
disp(cycleTable);

%% 4. AIRCRAFT ENGINE MODEL INPUTS

engineNames = {
    'Lycoming IO-360-A1B6';
    'Austro AE300';
    'P&W PT6E-67XP'};

engineTypes = {
    'Naturally Aspirated';
    'Turbocharged Diesel';
    'Turboprop'};

% Published reference power ratings (kW)
referencePower = [149.1,123.5,894.8];

% ASSUMED altitude-dependent model parameters
criticalAltitude = [0,10000,15000];

powerExponent = [1.00,0.85,0.70];

% Assumed modeling limits, not certified engine ceilings
modelLimit = [18000,25000,30000];

% Illustrative brake-specific fuel consumption (g/kWh)
referenceBSFC = [300,225,340];

bsfcCorrection = [0.12,0.08,0.10];

nEngines = length(engineNames);
nAltitude = length(altitude_ft);

power = zeros(nAltitude,nEngines);
BSFC = zeros(nAltitude,nEngines);

%% 5. ENGINE PERFORMANCE AT ALTITUDE

for j = 1:nEngines

    [~,~,rhoCritical] = ...
        atmosphereISA(criticalAltitude(j),R);

    for i = 1:nAltitude

        if altitude_ft(i) <= criticalAltitude(j)

            power(i,j) = referencePower(j);

        else

            power(i,j) = referencePower(j)* ...
                (rho(i)/rhoCritical)^powerExponent(j);

        end

        BSFC(i,j) = referenceBSFC(j)* ...
            (1 + bsfcCorrection(j)*(1-rho(i)/rho(1)));

    end
end

% Percentage of rated power retained
powerRetention = 100*power./referencePower;

% Fuel consumption at modeled maximum available power
% kW * g/kWh / 1000 = kg/h
fuelFlow = power.*BSFC/1000;

%% 6. SELECTED ALTITUDE RESULTS

selectedPower = interp1(altitude_ft,power, ...
    selectedAltitude_ft);

selectedRetention = interp1(altitude_ft, ...
    powerRetention,selectedAltitude_ft);

selectedBSFC = interp1(altitude_ft,BSFC, ...
    selectedAltitude_ft);

selectedFuelFlow = interp1(altitude_ft, ...
    fuelFlow,selectedAltitude_ft);

engineTable = table( ...
    engineNames(:), ...
    engineTypes(:), ...
    selectedPower(:), ...
    selectedRetention(:), ...
    selectedBSFC(:), ...
    selectedFuelFlow(:), ...
    'VariableNames',{'Engine','EngineType', ...
    'AvailablePower_kW','PowerRetention_pct', ...
    'EstimatedBSFC_g_kWh','EstimatedFuelFlow_kg_h'});

fprintf('\nILLUSTRATIVE ENGINE PERFORMANCE RESULTS\n');
disp(engineTable);

%% 7. MAXIMUM AVAILABLE ENGINE POWER

maxPower = max(power,[],1);

fprintf('\nMAXIMUM MODELED ENGINE POWER\n');

for j = 1:nEngines

    indices = find(abs(power(:,j)-maxPower(j)) < 1e-8);

    firstAltitude = altitude_ft(indices(1));
    lastAltitude = altitude_ft(indices(end));

    fprintf('\n%s\n',engineNames{j});
    fprintf('Maximum power: %.2f kW\n',maxPower(j));

    fprintf('Maximum power altitude range: %.0f to %.0f ft\n', ...
        firstAltitude,lastAltitude);

end

%% 8. COMPRESSION RATIO PARAMETRIC STUDY

ottoEfficiency = zeros(size(compressionSweep));
ottoWork = zeros(size(compressionSweep));

dieselEfficiency = zeros(size(compressionSweep));
dieselWork = zeros(size(compressionSweep));

dualEfficiency = zeros(size(compressionSweep));
dualWork = zeros(size(compressionSweep));

for i = 1:length(compressionSweep)

    r = compressionSweep(i);

    [ottoEfficiency(i),ottoWork(i)] = ...
        ottoCycle(T_selected,r,qInput,cv,gamma);

    [dieselEfficiency(i),dieselWork(i)] = ...
        dieselCycle(T_selected,r,qInput,cp,cv,gamma);

    [dualEfficiency(i),dualWork(i)] = ...
        dualCycle(T_selected,r,qInput, ...
        dualCVFraction,cp,cv,gamma);

end

%% 9. BRAYTON PRESSURE RATIO PARAMETRIC STUDY

braytonEfficiency = zeros(size(pressureSweep));
braytonWork = zeros(size(pressureSweep));

for i = 1:length(pressureSweep)

    rp = pressureSweep(i);

    [braytonEfficiency(i),braytonWork(i)] = ...
        braytonCycle(T_selected,rp,qInput,cp,gamma);

end

%% 10. MAXIMUM CYCLE TEMPERATURE STUDY

% Separate study with fixed ratios and variable peak temperature.
% Heat input is allowed to change in this study.

ottoTemperatureWork = nan(size(temperatureSweep));
braytonTemperatureWork = nan(size(temperatureSweep));

T2Otto = T_selected*compressionRatio^(gamma-1);

T2Brayton = T_selected* ...
    pressureRatio^((gamma-1)/gamma);

for i = 1:length(temperatureSweep)

    Tmax = temperatureSweep(i);

    if Tmax > T2Otto

        qOtto = cv*(Tmax-T2Otto);

        [~,ottoTemperatureWork(i)] = ...
            ottoCycle(T_selected,compressionRatio, ...
            qOtto,cv,gamma);

    end

    if Tmax > T2Brayton

        qBrayton = cp*(Tmax-T2Brayton);

        [~,braytonTemperatureWork(i)] = ...
            braytonCycle(T_selected,pressureRatio, ...
            qBrayton,cp,gamma);

    end

end

%% 11. NUMERICAL OPTIMIZATION

efficiencyArrays = {
    ottoEfficiency;
    dieselEfficiency;
    dualEfficiency;
    braytonEfficiency};

workArrays = {
    ottoWork;
    dieselWork;
    dualWork;
    braytonWork};

ratioArrays = {
    compressionSweep;
    compressionSweep;
    compressionSweep;
    pressureSweep};

optimalEfficiencyRatio = zeros(4,1);
optimalWorkRatio = zeros(4,1);

maxEfficiency = zeros(4,1);
maxSpecificWork = zeros(4,1);

for j = 1:4

    [maxEfficiency(j),idxEfficiency] = ...
        max(efficiencyArrays{j});

    [maxSpecificWork(j),idxWork] = ...
        max(workArrays{j});

    ratios = ratioArrays{j};

    optimalEfficiencyRatio(j) = ratios(idxEfficiency);
    optimalWorkRatio(j) = ratios(idxWork);

end

optimizationTable = table( ...
    cycleNames, ...
    optimalEfficiencyRatio, ...
    maxEfficiency*100, ...
    optimalWorkRatio, ...
    maxSpecificWork/1000, ...
    'VariableNames',{'Cycle','BestEfficiencyRatio', ...
    'MaxEfficiency_pct','BestWorkRatio','MaxWork_kJ_kg'});

fprintf('\nPARAMETRIC OPTIMIZATION RESULTS\n');
disp(optimizationTable);

fprintf(['Optimization is limited to the selected ', ...
    'ideal-cycle parameter ranges.\n']);

%% 12. MODEL VERIFICATION

assert(all(T > 0),'Invalid atmospheric temperature.');
assert(all(P > 0),'Invalid atmospheric pressure.');
assert(all(rho > 0),'Invalid atmospheric density.');

assert(abs(T(1)-288.15) < 0.01, ...
    'Sea-level temperature check failed.');

assert(abs(P(1)-101325) < 1, ...
    'Sea-level pressure check failed.');

assert(abs(rho(1)-1.225) < 0.005, ...
    'Sea-level density check failed.');

assert(all(isfinite(power(:))) && all(power(:)>0), ...
    'Invalid engine power.');

assert(all(cycleEfficiency>0 & cycleEfficiency<100), ...
    'Invalid cycle efficiency.');

% Analytical cycle efficiency checks

etaOttoCheck = ...
    1-1/compressionRatio^(gamma-1);

etaDieselCheck = 1- ...
    (1/compressionRatio^(gamma-1))* ...
    ((cutoffRatio^gamma-1)/(gamma*(cutoffRatio-1)));

etaDualCheck = 1- ...
    (alphaDual*cutoffDual^gamma-1)/ ...
    (compressionRatio^(gamma-1)* ...
    ((alphaDual-1)+gamma*alphaDual*(cutoffDual-1)));

etaBraytonCheck = ...
    1-1/pressureRatio^((gamma-1)/gamma);

analyticalEfficiency = [
    etaOttoCheck;
    etaDieselCheck;
    etaDualCheck;
    etaBraytonCheck];

calculatedEfficiency = [
    etaOtto;
    etaDiesel;
    etaDual;
    etaBrayton];

efficiencyError = abs(analyticalEfficiency- ...
    calculatedEfficiency);

assert(all(efficiencyError<1e-8), ...
    'Analytical cycle efficiency check failed.');

fprintf('\nMODEL VERIFICATION\n');
fprintf('Atmospheric checks: PASSED\n');
fprintf('Engine power checks: PASSED\n');
fprintf('Thermodynamic efficiency checks: PASSED\n');
fprintf('Analytical efficiency checks: PASSED\n');

for j = 1:nEngines

    if selectedAltitude_ft > modelLimit(j)

        fprintf(['WARNING: %s results at the selected ', ...
            'altitude are extrapolated.\n'],engineNames{j});

    end

end

fprintf(['\nNOTE: Engine altitude and fuel consumption ', ...
    'curves are illustrative estimates.\n']);

fprintf(['These curves have not been validated against ', ...
    'manufacturer performance maps.\n']);

%% 13. FIGURE FORMATTING

set(groot,'defaultAxesFontSize',12);
set(groot,'defaultAxesFontName','Arial');
set(groot,'defaultLineLineWidth',2);
set(groot,'defaultFigureColor','w');

colors = [
    0.00 0.35 0.70;
    0.85 0.33 0.10;
    0.15 0.55 0.30];

%% FIGURE 1: ATMOSPHERIC CONDITIONS

figure('Name','Atmospheric Conditions', ...
    'Position',[100 100 1000 750]);

tiledlayout(3,1);

nexttile;
plot(altitude_ft,T,'Color',colors(1,:));
ylabel('Temperature (K)');
title('Atmospheric Temperature');
grid on;
xlim([0 60000]);

nexttile;
plot(altitude_ft,P/1000,'Color',colors(2,:));
ylabel('Pressure (kPa)');
title('Atmospheric Pressure');
grid on;
xlim([0 60000]);

nexttile;
plot(altitude_ft,rho,'Color',colors(3,:));
xlabel('Altitude (ft)');
ylabel('Density (kg/m^3)');
title('Atmospheric Density');
grid on;
xlim([0 60000]);

sgtitle('International Standard Atmosphere');

%% FIGURE 2: AVAILABLE ENGINE POWER

figure('Name','Available Engine Power', ...
    'Position',[100 100 1000 600]);

plotEngineCurves(altitude_ft,power,modelLimit, ...
    engineNames,colors);

xlabel('Altitude (ft)');
ylabel('Available Power (kW)');
title('Estimated Available Engine Power vs. Altitude');

%% FIGURE 3: POWER RETENTION

figure('Name','Power Retention', ...
    'Position',[100 100 1000 600]);

plotEngineCurves(altitude_ft,powerRetention, ...
    modelLimit,engineNames,colors);

xlabel('Altitude (ft)');
ylabel('Power Retention (%)');
title('Estimated Engine Power Retention vs. Altitude');
ylim([0 105]);

%% FIGURE 4: FUEL CONSUMPTION

figure('Name','Fuel Consumption', ...
    'Position',[100 100 1000 750]);

tiledlayout(2,1);

nexttile;

plotEngineCurves(altitude_ft,BSFC, ...
    modelLimit,engineNames,colors);

ylabel('BSFC (g/kWh)');
title('Estimated Brake-Specific Fuel Consumption');

nexttile;

plotEngineCurves(altitude_ft,fuelFlow, ...
    modelLimit,engineNames,colors);

xlabel('Altitude (ft)');
ylabel('Fuel Flow (kg/h)');
title('Estimated Fuel Flow at Available Power');

sgtitle('Illustrative Engine Fuel Consumption');

%% FIGURE 5: IDEAL CYCLE COMPARISON

figure('Name','Thermodynamic Cycle Comparison', ...
    'Position',[100 100 1100 650]);

tiledlayout(1,3);

nexttile;
bar(cycleEfficiency,'FaceColor',colors(1,:));
set(gca,'XTick',1:4,'XTickLabel',cycleNames);
ylabel('Thermal Efficiency (%)');
title('Ideal Thermal Efficiency');
ylim([0 100]);
grid on;

nexttile;
bar(cycleWork,'FaceColor',colors(2,:));
set(gca,'XTick',1:4,'XTickLabel',cycleNames);
ylabel('Net Specific Work (kJ/kg)');
title('Net Specific Work');
grid on;

nexttile;
bar(cycleMaxTemperature,'FaceColor',colors(3,:));
set(gca,'XTick',1:4,'XTickLabel',cycleNames);
ylabel('Peak Temperature (K)');
title('Peak Cycle Temperature');
grid on;

sgtitle(sprintf( ...
    'Ideal Cycle Comparison at %.0f ft: Equal Heat Input', ...
    selectedAltitude_ft));

%% FIGURE 6: COMPRESSION RATIO STUDY

figure('Name','Compression Ratio Study', ...
    'Position',[100 100 1000 750]);

tiledlayout(2,1);

nexttile;
hold on;

plot(compressionSweep,ottoEfficiency*100, ...
    'Color',colors(1,:));

plot(compressionSweep,dieselEfficiency*100, ...
    'Color',colors(2,:));

plot(compressionSweep,dualEfficiency*100, ...
    'Color',colors(3,:));

ylabel('Thermal Efficiency (%)');
title('Effect of Compression Ratio on Efficiency');
legend('Otto','Diesel','Dual','Location','best');
grid on;

nexttile;
hold on;

plot(compressionSweep,ottoWork/1000, ...
    'Color',colors(1,:));

plot(compressionSweep,dieselWork/1000, ...
    'Color',colors(2,:));

plot(compressionSweep,dualWork/1000, ...
    'Color',colors(3,:));

xlabel('Compression Ratio');
ylabel('Net Specific Work (kJ/kg)');
title('Effect of Compression Ratio on Work Output');
legend('Otto','Diesel','Dual','Location','best');
grid on;

sgtitle('Piston Engine Cycle Parametric Study');

%% FIGURE 7: BRAYTON PRESSURE RATIO STUDY

figure('Name','Brayton Pressure Ratio Study', ...
    'Position',[100 100 1000 750]);

tiledlayout(2,1);

nexttile;

plot(pressureSweep,braytonEfficiency*100, ...
    'Color',colors(1,:));

ylabel('Thermal Efficiency (%)');
title('Effect of Pressure Ratio on Efficiency');
grid on;

nexttile;

plot(pressureSweep,braytonWork/1000, ...
    'Color',colors(2,:));

xlabel('Compressor Pressure Ratio');
ylabel('Net Specific Work (kJ/kg)');
title('Effect of Pressure Ratio on Work Output');
grid on;

sgtitle('Brayton Cycle Parametric Study');

%% FIGURE 8: MAXIMUM CYCLE TEMPERATURE STUDY

figure('Name','Maximum Temperature Study', ...
    'Position',[100 100 1000 600]);

hold on;

plot(temperatureSweep,ottoTemperatureWork/1000, ...
    'Color',colors(1,:));

plot(temperatureSweep,braytonTemperatureWork/1000, ...
    'Color',colors(2,:));

xlabel('Maximum Cycle Temperature (K)');
ylabel('Net Specific Work (kJ/kg)');
title('Effect of Maximum Cycle Temperature on Work Output');

legend('Otto Cycle','Brayton Cycle','Location','best');
grid on;

fprintf('\nAnalysis complete. Eight figures generated.\n');

%% LOCAL FUNCTIONS

function [T,P,rho] = atmosphereISA(altitude_ft,R)

    z = altitude_ft*0.3048;

    Re = 6356766;
    h = Re.*z./(Re+z);

    T0 = 288.15;
    P0 = 101325;

    g = 9.80665;
    L = -0.0065;

    T = zeros(size(h));
    P = zeros(size(h));

    T11 = T0+L*11000;

    P11 = P0*(T11/T0)^(-g/(R*L));

    lower = h <= 11000;
    upper = h > 11000;

    T(lower) = T0+L*h(lower);

    P(lower) = P0.* ...
        (T(lower)/T0).^(-g/(R*L));

    T(upper) = T11;

    P(upper) = P11.* ...
        exp(-g*(h(upper)-11000)/(R*T11));

    rho = P./(R.*T);

end

function [eta,w,T3] = ottoCycle(T1,r,qin,cv,gamma)

    T2 = T1*r^(gamma-1);

    T3 = T2+qin/cv;

    T4 = T3/r^(gamma-1);

    qout = cv*(T4-T1);

    w = qin-qout;

    eta = w/qin;

end

function [eta,w,T3,rc] = ...
    dieselCycle(T1,r,qin,cp,cv,gamma)

    T2 = T1*r^(gamma-1);

    T3 = T2+qin/cp;

    rc = T3/T2;

    assert(rc<r,'Invalid Diesel cycle cutoff ratio.');

    T4 = T3*(rc/r)^(gamma-1);

    qout = cv*(T4-T1);

    w = qin-qout;

    eta = w/qin;

end

function [eta,w,T4,alpha,rc] = ...
    dualCycle(T1,r,qin,f,cp,cv,gamma)

    T2 = T1*r^(gamma-1);

    qCV = f*qin;
    qCP = (1-f)*qin;

    T3 = T2+qCV/cv;

    T4 = T3+qCP/cp;

    alpha = T3/T2;

    rc = T4/T3;

    assert(rc<r,'Invalid Dual cycle cutoff ratio.');

    T5 = T4*(rc/r)^(gamma-1);

    qout = cv*(T5-T1);

    w = qin-qout;

    eta = w/qin;

end

function [eta,w,T3] = ...
    braytonCycle(T1,rp,qin,cp,gamma)

    T2 = T1*rp^((gamma-1)/gamma);

    T3 = T2+qin/cp;

    T4 = T3/rp^((gamma-1)/gamma);

    qout = cp*(T4-T1);

    w = qin-qout;

    eta = w/qin;

end

function plotEngineCurves(altitude,data,limits,names,colors)

    hold on;

    handles = gobjects(length(names),1);

    for j = 1:length(names)

        valid = altitude <= limits(j);

        extrapolated = altitude >= limits(j);

        handles(j) = plot(altitude(valid), ...
            data(valid,j),'-','Color',colors(j,:));

        plot(altitude(extrapolated), ...
            data(extrapolated,j),'--', ...
            'Color',colors(j,:), ...
            'HandleVisibility','off');

    end

    handles(end+1) = plot(nan,nan,'k--');

    labels = [names(:);{'Extrapolated estimate'}];

    legend(handles,labels,'Location','best');

    grid on;
    box on;

    xlim([0 60000]);

end
