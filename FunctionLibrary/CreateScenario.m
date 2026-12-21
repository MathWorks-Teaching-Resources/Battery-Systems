%[text] %[text:anchor:T_M_4E9C1A2C] # Create battery usage scenario
%[text] 

function [Time,Current,Voltage,SoC] = CreateScenario(opts)
% CreateScenario Simulate battery measurements at the requested sample times.
% The internal 0.01 s integration grid includes FinalTime, using a shorter
% last step when necessary.
arguments
    opts.FinalTime (1,1) double
    opts.SampleTime (1,1) double
    opts.SoC0 (1,1) double = 0.7
    opts.Type (1,1) string
    opts.MaxCurrent (1,1) double
    opts.AddNoise (1,1) logical
end
    
    % Retrieve parameters:
    FinalTime = opts.FinalTime;
    SampleTime = opts.SampleTime;
    SoC0 = opts.SoC0;
    Type = opts.Type;
    MaxCurrent = opts.MaxCurrent;
    Noise = opts.AddNoise;

    % Initialize current vector
    Time = 0:SampleTime:FinalTime;

    % Load battery data
    load(fullfile("Data","LiIonCell.mat"),"LiIon")
    Rpol = LiIon.Rpol;
    Cpol = LiIon.Cpol;
    Q = LiIon.Capacity;
    

    t = 0:1e-2:FinalTime;
    if t(end) < FinalTime
        t(end+1) = FinalTime;
    end
    i = zeros(size(t));
    vp = zeros(size(t));
    s = zeros(size(t));

    i(1) = ScenarioCurrent(t(1),MaxCurrent,Type);
    s(1) = SoC0;

    for k = 2:length(t)
        dt = t(k) - t(k-1);
        i(k) = ScenarioCurrent(t(k),MaxCurrent,Type);
        dvp = i(k)/Cpol - vp(k-1)/(Rpol*Cpol);
        ds = -i(k)/(3600*Q);
        s(k) = s(k-1) + dt*ds;
        vp(k) = vp(k-1) + dt*dvp;
    end

    OCV = interp1(LiIon.Characteristic.SoC,LiIon.Characteristic.OCV,s);
    IR = interp1(LiIon.Characteristic.SoC,LiIon.Characteristic.R0,s);
    v = OCV - IR.*i - vp;

    Current = interp1(t,i,Time);
    Voltage = interp1(t,v,Time);
    SoC = interp1(t,s,Time);

    if Noise
        Current = Current + 3e-3*randn(size(Current));
        Voltage = Voltage + 3e-3*randn(size(Voltage));
    end

end

function y = ScenarioCurrent(t,MaxCurrent,Type)
arguments
    t (1,1) double
    MaxCurrent (1,1) double
    Type (1,1) string
end
    switch Type
        case "Continuous Discharge"
            y = MaxCurrent;
        case "Periodic Discharge"
            y = MaxCurrent*sin(2*pi*t/100).^2;
        case "Pulsed Discharge"
            if mod(t,100) >= 20 && mod(t,100) < 50
                y = MaxCurrent;
            else
                y = 0;
            end
    end
end

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright"}
%---
