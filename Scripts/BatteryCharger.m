%[text] %[text:anchor:T_E1123C9D] # Battery Charger
%[text] [⇦ Return to the main menu](file:../MainMenu.m)
%[text] [⇦ Return to the Battery Management System menu](file:../FunctionLibrary/BatteryManagementSystem.m)
%[text] Explore the secrets behind battery chargers and understand different strategies for optimizing battery charge to ensure safety and sufficient charging for all your devices.
%[text]{"align":"center"} ![](text:image:2ad4)
%[text]{"align":"center"} 
%[text] 
%[text:tableOfContents]{"heading":"Table of Contents"}
%%
%[text] This live script is intended to be used with the code visible and output inline. On the **View** tab of the MATLAB Toolstrip, in the **View** section, select **Output Inline**. Alternately, select **Output Inline** using the icon ![live script output inline icon](text:image:0887) at the top right of the Live Editor pane.
%[text] ![Lightbulb mark](text:image:38d5) Interacting with this live script will help you become familiar with MATLAB as concepts and commands are introduced together. If you need more instruction, consider taking [MATLAB Onramp](https://matlabacademy.mathworks.com/details/matlab-onramp/gettingstarted), a free two-hour online tutorial that teaches the essentials of MATLAB.
%[text] ![Warning symbol](text:image:9aeb)   For an optimal experience, follow the instructions and steps in the given sequence. Proceed to a new section only after completing the preceding one. Some sections depend on variables created in prior sections, and they will generate errors if they run out of order.
%[text] The ![Try this icon](text:image:47e2)  and  ![Exercise icon](text:image:1ee7) icons refer to two different types of interactive activities that you will find in this script. The ![Try this icon](text:image:5fd7)  usually indicates an interaction where you will explore the visualization of some concept introduced in this script. The ![Exercise icon](text:image:0e91) interactions are designed to challenge your understanding of those concepts and may be used for grading and completion checks by your professor.
%%
%[text] %[text:anchor:H_7F4D53A6] ## Introduction to battery charger
%[text] 
%[text] In this module, we explored how to design a battery pack, model a battery, and estimate its charge, but we have overlooked how to charge a battery. We are all used to charging our devices (smartphones, computers, cars) using battery chargers. This everyday device can be complex, as its performance might affect the life expectancy of our batteries. We would not want to prematurely change a car battery pack because the charger made this battery age faster.
%[text] In this script, we will explore how to charge a battery using:
%[text] - Constant Current (CC)
%[text] - Constant Voltage (CV)
%[text] - Hybrid charge (CC-CV) \
%[text] We will be focusing on charging the same battery cell that has been studied throughout this module.
%[text] ![](text:image:853e) **Try.** Load the battery cell data.
  %[control:button:165b]{"position":[1,2]}
load(fullfile("Data","LiIonCell.mat"),"LiIon")
LiIon
Datasheet = LiIon.Characteristic
%%
%[text] %[text:anchor:H_73E4BE13] ## Constant current charging
%[text] A constant current charger is designed to charge batteries by supplying a fixed current, regardless of the battery's voltage level. This method is particularly effective for the initial stage of charging, ensuring a safe and efficient charging process by minimizing the risk of overcharging and maximizing battery lifespan.
%[text] We will simulate the charge of the battery cell considering an initial State of Charge of 30%. 
%[text] ![](text:image:1226) **Try.** Define charging current
ChargingCurrent =  1 % Charging Current (A) %[control:editfield:1bfc]{"position":[19,21]} %[text:anchor:M_370BA1FF]
SoC0 = 0.3 % Initial State of Charge (-)

  %[control:button:5545]{"position":[1,2]}
%[text] 
%[text] **Pro-tip.** Often, the charge/discharge rate is not expressed in Ampere but in C-rate. A C-rate of 1C means that the whole battery capacity would be charged/discharged in 1 hour. For example, our battery has a capacity of 2.8 A.h. A 1C discharge would correspond to a charge at 2.8 A. Low C-rates are often expressed in fractional form. A C/5 discharge means that it would take 5 hours to discharge the battery.
%%
%[text] ![Exercise icon](text:image:9563) **Exercise.** Based on the capacity of the battery (2.8 Ah) and the charging current you [defined previously](internal:M_370BA1FF), what would be the charger C-rate?
Crate =  0  %[control:editfield:7b1d]{"position":[9,11]}


  %[control:button:19bb]{"position":[1,2]}
CheckCrate(Crate,ChargingCurrent)
%%
%[text] Based on the equations developed in the [BatteryModeling.m](file:../FunctionLibrary/BatteryModeling.m), we can simulate the behavior of the battery cell during the charge cycle using the following formulas:
%[text]{"align":"center"} $\\text{SoC}^{k+1} = \\text{SoC}^k + \\frac{T\_s}{3600C}i\_c${"altText":"\text{SoC}^{k+1} = \text{SoC}^k + \frac{T\_s}{3600C}i\_c"}
%[text]{"align":"center"} $V\_\\text{Terminal} = OCV + i\_\\text{c}R\_0 ${"altText":"V\_\text{Terminal} = OCV + i\_\text{c}R\_0 "}
%[text]{"align":"center"} $i\_\\text{Terminal} = \\text{Const.}${"altText":"i\_\text{Terminal} = \text{Const.}"}
%[text] Where $\\text{SoC}\n^{k+1}${"altText":"\text{SoC} ^{k+1}"} and $\\text{SoC}^{k}${"altText":"\text{SoC}^{k}"} represent the new State of Charge and the previous State of Charge, $T\_s${"altText":"T\_s"} is the sampling time, $C${"altText":"C"} is the battery capacity in (A.h), $i\_c${"altText":"i\_c"} is the charging current, and $\\text{OCV}${"altText":"\text{OCV}"} is the open-circuit voltage. 
%[text] ![](text:image:86d4) **Try.** Select a sample time $T\_s${"altText":"T\_s"} (s).
Ts = 1 % Sample time (s) %[control:editfield:10d7]{"position":[6,7]}
  %[control:button:9291]{"position":[1,2]}

CheckTs(Ts)
%%
%[text] We can implement a function to update the State of Charge at every time step.
%[text] ![Exercise icon](text:image:326b) **Exercise.** Implement the SoC update function for a constant current charger.
%%
%[text] ## Help us Improve
%[text] [Share your feedback](<matlab: ShareFeedback>) to help us improve this module.
function SoC_kp1 = UpdateSoC(SoC_k,Ts,Q,i)

    % Modify code below:
    SoC_kp1 = SoC_k;

end


  %[control:button:7a00]{"position":[1,2]}
CheckSoCUpdate(@UpdateSoC)
%%
%[text] 
%[text] ![](text:image:1520) **Try.** Select a final time and run the simulation.
% Define the simulation time below:
TotalTime = 3600; % (s)

% Initialize Time vector:
Time = 0:Ts:TotalTime; % (s)

% Create simulation output:
Current = zeros(size(Time));
Voltage = zeros(size(Time));
SoC = zeros(size(Time));

% Compute battery properties:
BatteryProperties = griddedInterpolant(Datasheet.SoC,[Datasheet.OCV Datasheet.R0],"linear","nearest");
Prop = BatteryProperties(SoC0);
OCV = Prop(1);
R0 = Prop(2);
Cpol = LiIon.Cpol;
Rpol = LiIon.Rpol;
Q = LiIon.Capacity;
Mth = LiIon.ThermalMass;

% Define initial value:
SoC(1) = SoC0;
Current(1) = ChargingCurrent;
Voltage(1) = OCV + Current(1)*R0;


for k = 2:length(Time)
    % Update voltage and SoC Temperature:
    SoC(k) = UpdateSoC(SoC(k-1),Ts,Q,Current(k-1));
    Current(k) = ChargingCurrent;
    Voltage(k) = OCV + Current(k-1)*R0;

    % Compute new battery properties:
    Prop = BatteryProperties(SoC(k));
    OCV = Prop(1);
    R0 = Prop(2);
end
   %[control:button:6768]{"position":[1,2]}

plotCharge(Time,Current,Voltage,SoC,"CC charger")
%%
%[text] ![Exercise icon](text:image:72e9) **Exercise.** Increase the [discharge current](internal:M_370BA1FF) and re-run the simulation.
%[text] 
%[text] ![](text:image:5275) **Reflect.** Is it possible for the State of Charge to be over 100%?
%%
%[text] %[text:anchor:H_FD4BF336] ## Constant Voltage Charge
%[text] A constant voltage charger is a device that charges batteries by maintaining a steady voltage level, regardless of the battery's charge state or current draw. This approach is crucial during the latter stages of charging, as it prevents battery damage by avoiding excessive current flow and ensures the battery is topped up safely and efficiently to its maximum capacity.
%[text] Similarly, we can model the constant voltage charge using the following formulas:
%[text]{"align":"center"} $\\text{SoC}^{k+1} = \\text{SoC}^k + \\frac{T\_s}{3600C}i\_c${"altText":"\text{SoC}^{k+1} = \text{SoC}^k + \frac{T\_s}{3600C}i\_c"}
%[text]{"align":"center"} $V\_\\text{Terminal} = \\text{Const.}${"altText":"V\_\text{Terminal} = \text{Const.}"}
%[text]{"align":"center"} $i\_\\text{c} = \\frac{V\_\\text{Terminal} - OCV}{R\_0}${"altText":"i\_\text{c} = \frac{V\_\text{Terminal} - OCV}{R\_0}"}
%%
%[text] ![](text:image:3626) **Try.** Define charging voltage.
ChargingVoltage =  0 % Charging Voltage (V) %[control:editfield:0c1b]{"position":[19,21]} %[text:anchor:M_1BCBED55]

  %[control:button:94a9]{"position":[1,2]}
%%
%[text] To reuse the function developed for the constant-current charger, we can create a function computing the current as a function of the voltage applied to the battery cell.
%[text] ![Exercise icon](text:image:9582) **Exercise.** Compute the resulting current from the applied charging voltage.
function i = ComputeCurrent(Voltage,OCV,R0)

    % Modify code below:
    i = 0; 

end

  %[control:button:0169]{"position":[1,2]}
CheckComputeCurrent(@ComputeCurrent)
%%
%[text] ![](text:image:83c3) **Try.** Simulate the constant voltage charge.
% Define the simulation time below:
TotalTime = 3600; % (s)

% Initialize Time vector:
Time = 0:Ts:TotalTime;

% Create simulation output:
Current = zeros(size(Time));
Voltage = zeros(size(Time));
SoC = zeros(size(Time));

% Compute battery properties:
Prop = BatteryProperties(SoC0);
OCV = Prop(1);
R0 = Prop(2);
Cpol = LiIon.Cpol;
Rpol = LiIon.Rpol;
Q = LiIon.Capacity;
Mth = LiIon.ThermalMass;

% Define initial value:
SoC(1) = SoC0;
Voltage(1) = 3.7;
Current(1) = ComputeCurrent(Voltage(1),OCV,R0);

for k = 2:length(Time)
    % Update voltage and SoC Temperature:
    SoC(k) = UpdateSoC(SoC(k-1),Ts,Q,Current(k-1));
    Voltage(k) = ChargingVoltage;
    Current(k) = ComputeCurrent(Voltage(k-1),OCV,R0);

    % Compute new battery properties:
    Prop = BatteryProperties(SoC(k));
    OCV = Prop(1);
    R0 = Prop(2);
end

  %[control:button:0a0f]{"position":[1,2]}

plotCharge(Time,Current,Voltage,SoC,"CV charger")
%%
%[text] ![](text:image:093c) **Try.** Modify the [`ChargingVoltage`](internal:M_1BCBED55) to a slightly smaller OCV than the max OCV from the battery datasheet, for example:
%[text] ```matlabCodeExample
%[text] ChargingVoltage = max(Datasheet.OCV)-0.1;
%[text] ```
%[text] ![](text:image:448c) **Try.** Modify the [`ChargingVoltage`](internal:M_1BCBED55) to a slightly larger OCV than the max OCV from the battery datasheet, for example:
%[text] ```matlabCodeExample
%[text] ChargingVoltage = max(Datasheet.OCV)+0.1;
%[text] ```
%[text] ![](text:image:66de) **Try.** Modify the [`ChargingVoltage`](internal:M_1BCBED55) to equal the maximum OCV from the battery datasheet:
%[text] ```matlabCodeExample
%[text] ChargingVoltage = max(Datasheet.OCV);
%[text] ```
%[text] **Reflect.** What voltage is required to be able to charge the battery to 100%? 
%[text] **Reflect.** Looking at the power applied to the battery, would you recommend charging a battery from low SoC (\<50%) to 100% with a constant voltage charger?
%%
%[text] %[text:anchor:H_0AD3B7F6] ## Hybrid Charger
%[text] Constant current chargers can be dangerous. They have the potential to over-charge the battery. On the other hand, the constant voltage charger stops charging when the battery voltage equals the charging voltage, avoiding potential overcharge. However, they tend to require high power when the battery charge is low.
%[text] In this part of the script, we will implement a hybrid charger, starting the charge with constant current and switching to constant voltage when the charge is above a certain threshold.
%%
%[text] ![](text:image:4b9b) **Try.** Define your switch condition from CC to CV
% Define the simulation time below:
TotalTime = 3600;
ChargingCurrent = 1; %[control:slider:20a6]{"position":[19,20]}
ChargingVoltage = max(Datasheet.OCV);

% Initialize Time vector:
Time = 0:Ts:TotalTime;

% Create simulation output:
Current = zeros(size(Time));
Voltage = zeros(size(Time));
SoC = zeros(size(Time));

% Define initial value:
SoC(1) = SoC0;
Current(1) = ChargingCurrent;
Voltage(1) = OCV + Current(1)*R0;

for k = 2:length(Time)

    if SoC(k-1) < 0.9 %[control:slider:2779]{"position":[19,22]}
        % CC charging
        Current(k) = ChargingCurrent;
        Voltage(k) = OCV + Current(k-1)*R0;
    else
        % CV charging
        Voltage(k) = ChargingVoltage;
        Current(k) = ComputeCurrent(Voltage(k-1),OCV,R0);
    end
    SoC(k) = UpdateSoC(SoC(k-1),Ts,Q,Current(k-1));

    % Compute new battery properties:
    Prop = BatteryProperties(SoC(k));
    OCV = Prop(1);
    R0 = Prop(2);
end

  %[control:button:40c9]{"position":[1,2]}

plotCharge(Time,Current,Voltage,SoC,"Hybrid CC-CV charger")
%[text] ![](text:image:48de) **Reflect.** Can you find parameters allowing a safe (no overcharging) and smooth (no rapid change in power) charging of the battery cell?
%%
%[text] %[text:anchor:H_30CA9958] ## Further Exploration
%[text] If you wanted to model a similar battery charging or discharging with Simulink, you could use the [Battery CC-CV](https://mathworks.com/help/simscape-battery/ref/batterycccv.html) block. To learn more about this block, check out the following documentation example showcasing it to control a battery's charge and discharge: [Battery Charging and Discharging example](https://mathworks.com/help/releases/R2024a/simscape-battery/ug/battery-constant-current-constant-voltage.html).
%%
%[text] %[text:anchor:H_1869B229] ## Conclusion
%[text] In simple terms, battery chargers are very important because they help prevent batteries from getting damaged by overcharging and aging too quickly. The charger we talked about uses a special computer program to ensure batteries charge safely and well. This same idea can be used to make better battery systems for things like electric cars, which need more complex and careful charging to work right. This shows how smart charging methods can improve how long batteries last and how well they work, especially for the future of electric vehicles.
%[text] 
%[text] [⇦ Return to the main menu](file:../MainMenu.m)
%[text] [⇦ Return to the Battery Management System menu](file:../FunctionLibrary/BatteryManagementSystem.m)
%%
%[text] %[text:anchor:H_40F9CE4B] ## Helper functions
function CheckCrate(C_rate,CC_rate)
    if ismembertol(C_rate,CC_rate/2.8,1e-3)
        disp("Good job! You computed the C-rate correctly.")
    else
        warning("The C-rate can be compute as current (Amp) divided by capacity (Amp.hr).")
    end
end

function CheckSoCUpdate(fun)
    s = rand;
    T = rand;
    Q = rand;
    i = rand;
    if fun(s,T,Q,i) == s + T/(3600*Q)*i;
        disp("Good job! The SoC update is implemented correctly.")
    else
        warning("The update of SoC should be identical to the mathematical formula above.")
    end
end

function CheckComputeCurrent(fun)
    v = rand;
    o = rand;
    R = rand;
    if fun(v,o,R) == (v-o)/R
        disp("Good job! The current is implemented correctly.")
    else
        warning("The current should be identical to the mathematical formula above.")
    end
end

function plotCharge(Time,Current,Voltage,SoC,text)
    figure
    tiledlayout(4,1)
    nexttile
    plot(Time,Current)
    try
        ylim([0 1.1*max(Current)])
    catch 
    end
    xlim([0 max(Time)])
    title(text)
    grid on
    ylabel("Current (A)")
    nexttile
    plot(Time,Voltage)
    try
        xlim([0 max(Time)])
    catch
    end
    grid on
    ylabel("Voltage (V)")
    nexttile
    plot(Time,Voltage.*Current)
    xlim([0 max(Time)])
    ylabel("Power (W)")
    grid on
    nexttile
    plot(Time,SoC)
    xlim([0 max(Time)])
    grid on
    ylabel("SoC (-)")
    try
        ylim([0 max(SoC)])
    catch 
    end
end

function CheckTs(Ts)
    if Ts < 0
        error("The sample time should be positive.")
    end
    if Ts > 5
        warning("You can continue with this large sample time, but the estimator might fail in some of the scenario considered later in this script.")
    end
end
%[text] [⇦ Return to the main menu](file:../MainMenu.m)
%[text] [⇦ Return to the Battery Management System menu](file:../FunctionLibrary/BatteryManagementSystem.m)

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":40}
%---
%[text:image:2ad4]
%   data: {"align":"baseline","height":382,"src":"data:image\/svg+xml;base64,PHN2ZyB3aWR0aD0iMTM1OCIgaGVpZ2h0PSIxNDc1IiB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHhtbG5zOnhsaW5rPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5L3hsaW5rIiB4bWw6c3BhY2U9InByZXNlcnZlIiBvdmVyZmxvdz0iaGlkZGVuIj48ZGVmcz48Y2xpcFBhdGggaWQ9ImNsaXAwIj48cmVjdCB4PSIxMDczIiB5PSI2MzMiIHdpZHRoPSIxMzU4IiBoZWlnaHQ9IjE0NzUiLz48L2NsaXBQYXRoPjwvZGVmcz48ZyBjbGlwLXBhdGg9InVybCgjY2xpcDApIiB0cmFuc2Zvcm09InRyYW5zbGF0ZSgtMTA3MyAtNjMzKSI+PHBhdGggZD0iTTAgMTkwQy0yLjIzNDM1ZS0xNCA4NS4wNjU5IDc4LjU3NC0yLjQxODk1ZS0xNCAxNzUuNS00LjgzNzllLTE0IDI3Mi40MjYtOS42NzU4MWUtMTQgMzUxIDg1LjA2NTkgMzUxIDE5MCAzNTEgMjk0LjkzNCAyNzIuNDI2IDM4MCAxNzUuNSAzODAgNzguNTc0IDM4MC0xLjExNzE3ZS0xMyAyOTQuOTM0IDAgMTkwWiIgZmlsbC1ydWxlPSJldmVub2RkIiB0cmFuc2Zvcm09Im1hdHJpeCgtMSAwIDAgMSAyMzk2IDE3MjgpIi8+PHBhdGggZD0iTTAgMTM5Qy0xLjU3ODY4ZS0xNCA2Mi4yMzI0IDU1LjUxNjctMS43Njk2NmUtMTQgMTI0LTMuNTM5MzFlLTE0IDE5Mi40ODMtNy4wNzg2MmUtMTQgMjQ4IDYyLjIzMjQgMjQ4IDEzOSAyNDggMjE1Ljc2OCAxOTIuNDgzIDI3OCAxMjQgMjc4IDU1LjUxNjcgMjc4LTcuODkzNDJlLTE0IDIxNS43NjggMCAxMzlaIiBzdHJva2U9IiNDMDAwMDAiIHN0cm9rZS13aWR0aD0iOS4xNjY2NyIgc3Ryb2tlLWxpbmVqb2luPSJyb3VuZCIgc3Ryb2tlLW1pdGVybGltaXQ9IjEwIiBmaWxsPSIjQkZCRkJGIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIHRyYW5zZm9ybT0ibWF0cml4KC0xIDAgMCAxIDIzNDcuNSAxNzcyLjUpIi8+PHBhdGggZD0iTTEuNzcwNTQgMTY5LjkwMUM2LjA2NDA0IDE3OC41MTUgMzEuMTkwMyAxNzMuNDEgNDQuNzA3MyAxNjUuMTE1IDU4LjIyNDQgMTU2LjgxOSA2Ni4xNzU5IDEzMy42ODYgODIuODczMyAxMjAuMTI2IDk5LjU3MDggMTA2LjU2NiAxMjIuNzg5IDg5LjQ5NjIgMTQ0Ljg5MyA4My43NTI5IDE2Ni45OTcgNzguMDA5NiAxOTIuMTI0IDc4LjE2OSAyMTUuNSA4NS42NjcxIDIzOC44NzcgOTMuMTY1MiAyNjkuMDkxIDExNC43MDIgMjg1LjE1MyAxMjguNzQxIDMwMS4yMTUgMTQyLjc4IDI5NS4wMTMgMTYyLjQwMyAzMTEuODY5IDE2OS45MDEgMzI4LjcyNiAxNzcuMzk5IDM2OC4zMjMgMTc0LjY4NyAzODYuMjkzIDE3My43MjkgNDA0LjI2MyAxNzIuNzcyIDQxNi4zNDggMTcxLjY1NSA0MTkuNjg4IDE2NC4xNTcgNDIzLjAyOCAxNTYuNjU5IDQyMC40ODMgMTQ5LjQ4IDQwNi4zMyAxMjguNzQxIDM5Mi4xNzcgMTA4LjAwMiAzNjYuNDE1IDYxLjA5OTIgMzM0Ljc2OSAzOS43MjE4IDMwMy4xMjMgMTguMzQ0NCAyNTMuMTg5IDMuMDI5MDIgMjE2LjQ1NCAwLjQ3NjY0NyAxNzkuNzE5LTIuMDc1NzMgMTQ3LjI3OSA1LjU4MTc2IDExNC4zNiAyNC40MDY4IDgxLjQ0MjIgNDMuMjMxOCAzNy43MTA0IDg4Ljg1OCAxOC45NDUzIDExMy40MjYgMC4xODAxNTkgMTM3Ljk5NC0yLjUyMjk1IDE2MS4yODYgMS43NzA1NCAxNjkuOTAxWiIgZmlsbD0iI0Q3ODgyNCIgZmlsbC1ydWxlPSJldmVub2RkIiB0cmFuc2Zvcm09Im1hdHJpeCgtMSAwIDAgMSAyNDMxIDE2NzQpIi8+PHBhdGggZD0iTTYzLjkxOTYgOC41NjA4IDMwNi4yNDIgMi44NTM0OCA2MzYuMzM0IDAgNjY0IDAgNjY0IDAgNjQ1Ljg3NCA2Mi43NzkxIDY0NS44NzQgNjIuNzc5MUM2NDEuMTA0IDY4LjE2OTMgNjI3LjkwNiA4Ny4xOTMxIDYxNy4yNTMgOTUuMTE5NyA2MDYuNiAxMDMuMDQ2IDYwNC44NTEgMTA2LjY5MiA1ODEuOTU0IDExMC4zMzkgNTU5LjA1OCAxMTMuOTg1IDU0OC43MjIgMTE2LjgzOSA0NzkuODc0IDExNi45OTcgNDExLjAyNSAxMTcuMTU2IDE2OC44NjIgMTExLjI5IDE2OC44NjIgMTExLjI5TDEwOC43NTkgMTEwLjMzOSAwIDEwNy40ODUgMCAxMDcuNDg1IDYzLjkxOTYgOC41NjA4WiIgZmlsbD0iIzdGN0Y3RiIgZmlsbC1ydWxlPSJldmVub2RkIiB0cmFuc2Zvcm09Im1hdHJpeCgtMSAwIDAgMSAyMTA0IDE4MzUpIi8+PHBhdGggZD0iTTI3Mi41OCAxLjkxODQ3QzI2NC45NDQtMy45NjczMiAyMjAuNTU4IDUuMjU4ODIgMTk4LjEyNiA4LjU5OTUzIDE3NS42OTUgMTEuOTQwMiAxMzcuOTkgMjEuOTYyIDEzNy45OSAyMS45NjJMMTM3Ljk5IDIxLjk2MiA1Ni44NTQ4IDM1LjMyNDVDMzcuMjg2OCAzOC41MDU5IDI5Ljk2ODggMzYuOTE1NCAyMC41ODI2IDQxLjA1MTQgMTEuMTk2NCA0NS4xODc0IDMuMDgyNzMgNTEuMDczMiAwLjUzNzQ0NiA2MC4xNDA0LTIuMDA4MiA2OS4yMDc2IDUuMzA5ODEgOTUuNDU1NSA1LjMwOTgxIDk1LjQ1NTVMNS4zMDk4MSA5NS40NTU1IDk5LjgwODkgMTAzLjA5MUMxMTcuMTQ5IDEwNC4wNDYgNzcuMDU5MiAxMDAuODY0IDEwOS4zNTQgMTAxLjE4MiAxNDEuNjUgMTAxLjUgMjkzLjU3OSAxMDUgMjkzLjU3OSAxMDVMMjkzLjU3OSAxMDVDMjkyLjc4NCAxMDIuMTM3IDI5Ny4wOCA5OC4wMDEgMjg4LjgwNyA4Ny44MTk5IDI4MC41MzQgNzcuNjM5MiAyNDYuNDg5IDU5LjAyNjkgMjQzLjk0NCA0My45MTQ2IDI0MS4zOTggMjguODAyNCAyODAuMjE2IDcuODA0MjYgMjcyLjU4IDEuOTE4NDdaIiBmaWxsPSIjMDA3MEMwIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIHRyYW5zZm9ybT0ibWF0cml4KC0xIDAgMCAxIDIyODggMTg0MSkiLz48cGF0aCBkPSJNMCAzNjMgMTA3LjA4NyAzNjEuNzI2IDEwNy4wODcgMzYxLjcyNkMxMTYuNDM2IDM0My4yNTggMTQyLjE0NiAyODYuMTU0IDE2My4xOCAyNTAuOTE1IDE4NC4yMTUgMjE1LjY3NyAyMjEuMzk5IDE2Ny45MTQgMjMzLjI5NyAxNTAuMjk1IDI0NS4xOTYgMTMyLjY3NiAyMzguMzk3IDE3MC4yNDkgMjM0LjU3MiAxNDUuMiAyMzAuNzQ3IDEyMC4xNTEgMjEwLjM1IDAgMjEwLjM1IDBMMjEwLjM1IDBDMTkyLjUwMiAyOC4yMzMyIDEzNy4yNTkgMTA4LjQ3NSAxMDMuMjYyIDE2OS40IDY5LjI2NjQgMjMwLjMyNCAzNy44MjAxIDI5Ny45MzYgMCAzNjNaIiBmaWxsPSIjMDA3MEMwIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIHRyYW5zZm9ybT0ibWF0cml4KC0xIDAgMCAxIDE1NDAgMTQ3MikiLz48cGF0aCBkPSJNMy45MTUwOSAxNy4zOTg4Qy03LjYwNDE1IDI3LjA2MjMgOS45NjI3OSA1OS4xNzk5IDkuOTYyNzkgNTkuMTc5OSAxMS40MDI4IDY2LjI4NTYgMC4xNzEyNDcgNjEuNTk1OSAxMi41NTQzIDYwLjAzMjUgMjQuOTM3NCA1OC40NjkxIDcxLjQ0NjUgNTIuMzU4NSA4NC4yNjE3IDQ5LjgwMDQgOTcuMDc3IDQ3LjI0MjIgOTAuMzA5NCA1Mi43ODUgODkuNDQ1NiA0NC42ODQ1IDg4LjU4MTcgMzYuNTg0IDkyLjc1NzMgNi4xNzE4NyA3OS4wNzgzIDEuMTk3NzggNjUuMzk5Mi0zLjc3NjMxIDE1LjQzNDMgNy43MzUyNSAzLjkxNTA5IDE3LjM5ODhaIiBmaWxsPSIjRDc4ODI0IiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIHRyYW5zZm9ybT0ibWF0cml4KC0xIDAgMCAxIDEzMTggMTYyMykiLz48cGF0aCBkPSJNMCAxOTBDLTIuMjM0MzVlLTE0IDg1LjA2NTkgNzguNTc0MS0yLjQxODk1ZS0xNCAxNzUuNS00LjgzNzllLTE0IDI3Mi40MjYtOS42NzU4MWUtMTQgMzUxIDg1LjA2NTkgMzUxIDE5MCAzNTEgMjk0LjkzNCAyNzIuNDI2IDM4MCAxNzUuNSAzODAgNzguNTc0MSAzODAtMS4xMTcxOGUtMTMgMjk0LjkzNCAwIDE5MFoiIGZpbGwtcnVsZT0iZXZlbm9kZCIgdHJhbnNmb3JtPSJtYXRyaXgoLTEgMCAwIDEgMTQyNCAxNzI4KSIvPjxwYXRoIGQ9Ik0wIDEzOUMtMS41Nzg2OGUtMTQgNjIuMjMyNCA1NS41MTY3LTEuNzY5NjZlLTE0IDEyNC0zLjUzOTMxZS0xNCAxOTIuNDgzLTcuMDc4NjJlLTE0IDI0OCA2Mi4yMzI0IDI0OCAxMzkgMjQ4IDIxNS43NjggMTkyLjQ4MyAyNzggMTI0IDI3OCA1NS41MTY3IDI3OC03Ljg5MzQyZS0xNCAyMTUuNzY4IDAgMTM5WiIgc3Ryb2tlPSIjQzAwMDAwIiBzdHJva2Utd2lkdGg9IjkuMTY2NjciIHN0cm9rZS1saW5lam9pbj0icm91bmQiIHN0cm9rZS1taXRlcmxpbWl0PSIxMCIgZmlsbD0iI0JGQkZCRiIgZmlsbC1ydWxlPSJldmVub2RkIiB0cmFuc2Zvcm09Im1hdHJpeCgtMSAwIDAgMSAxMzc1LjUgMTc3Mi41KSIvPjxwYXRoIGQ9Ik0xOS4wNTc5IDEzLjU5NTJDMy4xODI4NiAyNi43NjI2IDAuNDMwOTUyIDQwLjU2NzIgMC4wMDc1NTQyNSA3OS44NTctMC40MTU4NDQgMTE5LjE0NyAxNi41MTc5IDI0OS4zMzUgMTYuNTE3OSAyNDkuMzM1TDE2LjUxNzkgMjQ5LjMzNUMxOC42MzQ1IDI1My43OTUgMjEuMTc0NiAyNzIuMDU5IDI5LjIxODEgMjc2LjA5NCAzNy4yNjE1IDI4MC4xMjkgNTguNjQwMSAyODAuNTU0IDY0Ljc3ODUgMjczLjU0NSA3MC45MTY4IDI2Ni41MzcgNjYuODk1NCAyNjguODczIDY2LjA0ODcgMjM0LjA0MyA2NS4yMDE5IDE5OS4yMTQgNTkuNjk4NCA2NC41NjU4IDU5LjY5ODQgNjQuNTY1OEw1OS42OTg0IDY0LjU2NThDNjYuNjgzNiA1OC44MzE3IDk1LjY4MjIgNDAuNzc5NCAxMDEuNjA5IDMwLjE2MDQgMTA3LjUzNiAxOS41NDE1IDEwOS4yMjkgMy4xODg0NiA5NS4yNTg4IDAuODUyNTE4IDgxLjI4ODgtMS40ODM3OSAzNC45MzMgMC40Mjc3MDMgMTkuMDU3OSAxMy41OTUyWiIgZmlsbD0iIzAwNzBDMCIgZmlsbC1ydWxlPSJldmVub2RkIiB0cmFuc2Zvcm09Im1hdHJpeCgtMSAwIDAgMSAxMzI5IDE2NTQpIi8+PHBhdGggZD0iTTE5Ni41NTIgMjIuMTE4NCAxNjguOTI4IDIyLjExODRDMTU1LjgwNyAyMi4zNDg1IDEzNS41NSAyNi4wMjc5IDExNy44MjUgMjMuNDk4MyAxMDAuMSAyMC45Njg3IDc3LjMxMDIgMTAuODQ5OSA2Mi41Nzc2IDYuOTQwMzkgNDcuODQ1IDMuMDMwOTIgMzguMTc2Ni0wLjQxODcxNyAyOS40MjkxIDAuMDQxMTE0MyAyMC42ODE2IDAuNTAwOTQ2IDE0LjY5NjUgMy40OTAzOSAxMC4wOTI2IDkuNjk5NzQgNS40ODg3MSAxNS45MDkxLTMuOTQ5MzkgMjkuMDE3MyAxLjgwNTM4IDM3LjI5NjUgNy41NjAxNiA0NS41NzU2IDQ0LjYyMjMgNTkuMzczOCA0NC42MjIzIDU5LjM3MzhMNDQuNjIyMyA1OS4zNzM4IDk3LjEwNyA2OS4wMzI4IDk3LjEwNyA2OS4wMzI4Qzk5Ljg2OTQgNzMuMTcyMyAxMDQuNzA0IDg5LjczMDIgMTEzLjY4MSA5My44Njk4IDEyMi42NTkgOTguMDA5NCAxNTAuOTczIDkzLjg2OTggMTUwLjk3MyA5My44Njk4TDE1MC45NzMgOTMuODY5OEMxNTMuMDQ1IDEwMy4yOTkgMTQ1LjkwOSA0MS4yMDU5IDE2My40MDQgMTUwLjQ0MyAxODAuODk5IDI1OS42OCAyNTUuOTQzIDc0OS4yOTEgMjU1Ljk0MyA3NDkuMjkxTDI1NS45NDMgNzQ5LjI5MUMyNjEuOTI4IDc1OS44NjkgMjg0LjQ4NyA4MTcuMTMzIDI5MS44NTQgODEyLjc2MyAyOTkuMjIgODA4LjM5NCAzMTMuMDMyIDgzNS43NiAzMDAuMTQxIDcyMy4wNzQgMjg3LjI1IDYxMC4zODcgMjI3LjE2OCAyMzUuOTkzIDIxNC41MDcgMTM2LjY0NSAyMDEuODQ3IDM3LjI5NjUgMjIwLjAzMiAxMzAuNjY1IDIyNC4xNzYgMTI2Ljk4NiAyMjguMzE5IDEyMy4zMDYgMjMyLjQ2MyAxMTMuNjQ3IDIzOS4zNjkgMTE0LjU2NyAyNDYuMjc1IDExNS40ODcgMjUyLjAzIDEzMS4xMjUgMjY1LjYxMSAxMzIuNTA1IDI3OS4xOTMgMTMzLjg4NSAzMjAuODU5IDEyMi44NDYgMzIwLjg1OSAxMjIuODQ2TDMyMC44NTkgMTIyLjg0NkMzMzIuNTk5IDEyNC42ODYgMzgwLjQ4IDEzNi44NzUgMzkxLjI5OSAxMzMuODg1IDQwMi4xMTggMTMwLjg5NSAzODUuNzc0IDEwNC45MDggMzg1Ljc3NCAxMDQuOTA4TDM4NS43NzQgMTA0LjkwOEMzNzIuMTkyIDk5Ljg0OTEgMzIyLjAxIDg1LjM2MDkgMzA0LjI4NSA3NC41NTIyIDI4Ni41NTkgNjMuNzQzNSAyNzkuNDIzIDQwLjA1NjIgMjc5LjQyMyA0MC4wNTYyTDI3OS40MjMgNDAuMDU2MiAxOTYuNTUyIDIyLjExODRaIiBmaWxsPSIjNDA0MDQwIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIHRyYW5zZm9ybT0ibWF0cml4KC0xIDAgMCAxIDE1OTAgNjMzKSIvPjxwYXRoIGQ9Ik0zNi43OTU1IDI5MC42NSAwIDIyLjk4OTIgMCAyMi45ODkyQzEyLjk3ODEgMjAuNTUwNiA2NC40NjM3IDcuOTI3ODcgNzcuODY5OCA4LjM1ODMzIDkxLjI3NiA4Ljc4ODc4IDc0LjczMjMtMTkuNDY5MyA4MC40MzcxIDI1LjU3MTIgODYuMTQxOCA3MC42MTE3IDEwNi41MzYgMjM1LjEzOCAxMTIuMDk4IDI3OC42MDEgMTE3LjY2MSAzMjIuMDYzIDEyNS43OSAyODUuNzczIDExMy44MSAyODYuMzQ3IDEwMS44MyAyODYuOTIgNzEuMDI0MSAyODQuNDgyIDM2Ljc5NTUgMjkwLjY1WiIgZmlsbD0iIzAwNzBDMCIgZmlsbC1ydWxlPSJldmVub2RkIiB0cmFuc2Zvcm09Im1hdHJpeCgtMSAwIDAgMSAxMzQ5IDEzNDgpIi8+PHBhdGggZD0iTTAuNDg2MDA2IDk1LjY1NjFDLTQuOTUxMjggMTA0Ljc3OCAzNi41NDQ2IDY0LjcyODEgNTguODY2MiA1OC4wMjk1IDgxLjE4NzkgNTEuMzMwOSAxMTIuODExIDUyLjE4NjMgMTM0LjQxNyA1NS40NjQzIDE1Ni4wMjMgNTguNzQyNCAxNzUuMzQxIDc1LjI3NTEgMTg4LjUwNSA3Ny42OTgxIDIwMS42NjkgODAuMTIxIDIwNC42NzQgNzMuNzA3NSAyMTMuNDAyIDcwLjAwMTggMjIyLjEzIDY2LjI5NjEgMjQwLjg3NSA1NS40NjQzIDI0MC44NzUgNTUuNDY0M0wyNDAuODc1IDU1LjQ2NDNDMjQ2LjMxMiA1Ni40NjIgMjc4LjM2NSA2Ny4wMDg2IDI3My41IDYxLjQ1MDEgMjY4LjYzNCA1NS44OTE3IDI0Mi4wMiAzMS44MDQ5IDIxMS42ODUgMjIuMTEzNCAxODEuMzUxIDEyLjQyMTkgMTI1LjgzMi03Ljk1OTQ5IDkxLjQ5MDYgMy4yOTk5NCA1Ny4xNDkzIDE0LjU1OTQgNS45MjMyOSA4Ni41MzQ1IDAuNDg2MDA2IDk1LjY1NjFaIiBmaWxsPSIjMDA3MEMwIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIHRyYW5zZm9ybT0ibWF0cml4KC0xIDAgMCAxIDEzODggMTY4NCkiLz48cGF0aCBkPSJNMTQuMzA4NyAwIDAgNDcuMTExNCAwIDQ3LjExMTRDMi44MDU4MyA0Ny41Mzk4IDEyLjkwNjIgNTUuOTYyNSAxNi44MzM5IDQ5LjY4MTIgMjAuNzYxNyA0My4zOTk5IDIyLjE2NDYgMjYuNDEwOSAxNC4zMDg3IDBaIiBmaWxsPSIjRkZGRjAwIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiIHRyYW5zZm9ybT0ibWF0cml4KC0xIDAgMCAxIDE0OTcgNjUzKSIvPjxwYXRoIGQ9Ik0xNS4wMjQyIDAgMCA0Ny4xMTE0IDAgNDcuMTExNEMyLjk0NjEzIDQ3LjUzOTggMTMuNTUxNSA1NS45NjI1IDE3LjY3NTYgNDkuNjgxMiAyMS43OTk4IDQzLjM5OTkgMjMuMjcyOCAyNi40MTA5IDE1LjAyNDIgMFoiIGZpbGw9IiNGRkZGMDAiIGZpbGwtcnVsZT0iZXZlbm9kZCIgdHJhbnNmb3JtPSJtYXRyaXgoLTEgMCAwIDEgMTMwNSA3MDUpIi8+PHBhdGggZD0iTTUzLjkzMDYgMCA4MS44NjM0IDMwLjk2MyA3MC4zNDE0IDM0LjYxNDQgMTA1LjUyNSA2MS4xNDY4IDk0LjAwMjkgNjUuNTc3MyAxMzcuNSAxMTAgNjMuNzMzOCA3NS45NTYgNzcuODAyMSA3MS4yMzAxIDMxLjk2ODcgNDkuNDIzNiA0OC4zOTI0IDQyLjY4NjEgMCAxOS44MTAyWiIgZmlsbD0iI0ZGRkYwMCIgZmlsbC1ydWxlPSJldmVub2RkIiB0cmFuc2Zvcm09Im1hdHJpeCgtMC45OTIzODkgLTAuMTIzMTM5IC0wLjEyMzEzOSAwLjk5MjM4OSAxODM3LjUzIDE4NTEuMTYpIi8+PHBhdGggZD0iTTE4MjMgMTgzNkMxODYzLjg0IDE3MDQuNiAxOTA0LjY5IDE1NzMuMiAxOTY4Ljc1IDE1MTQuNjUgMjAzMi44MiAxNDU2LjA5IDIxNDYuMTkgMTUzMy45MyAyMjA3LjM5IDE0ODQuNjUgMjI2OC42IDE0MzUuMzggMjMyMC41MiAxMjg5LjIyIDIzMzYgMTIxOSIgc3Ryb2tlPSIjMjI4QjIyIiBzdHJva2Utd2lkdGg9IjEzLjc1IiBzdHJva2UtbGluZWpvaW49InJvdW5kIiBzdHJva2UtbWl0ZXJsaW1pdD0iMTAiIGZpbGw9Im5vbmUiIGZpbGwtcnVsZT0iZXZlbm9kZCIvPjxwYXRoIGQ9Ik0yNDIyLjM0IDExMjYuMzMgMjQwNy4wNyAxMTgxLjkxQzIzOTguNjQgMTIxMi42MSAyMzY1LjQgMTIzMC4yNSAyMzMyLjg1IDEyMjEuMyAyMzAwLjI5IDEyMTIuMzYgMjI4MC43MyAxMTgwLjIyIDIyODkuMTcgMTE0OS41MkwyMzA0LjQ0IDEwOTMuOTNaIiBmaWxsPSIjMjI4QjIyIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiLz48cGF0aCBkPSJNMjM2Ny43MyAxMDMzLjEgMjM0NS44NyAxMTEyLjY2IDIzMTkuMzUgMTEwNS4zNyAyMzQxLjIxIDEwMjUuODJaIiBmaWxsPSIjMjI4QjIyIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiLz48cGF0aCBkPSJNMjQyMi42NSAxMDQ4Ljc5IDI0MDAuNzkgMTEyOC4zNCAyMzc0LjI4IDExMjEuMDYgMjM5Ni4xNCAxMDQxLjVaIiBmaWxsPSIjMjI4QjIyIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiLz48L2c+PC9zdmc+","width":351}
%---
%[text:image:0887]
%   data: {"align":"middle","height":24,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAABgAAAAYCAYAAADgdz34AAAAjElEQVR42mP4\/\/8\/AwgnJiYapKamfgfS\/ynBUDMMYOYywBggiYcPH\/6nFIDMAJmFYQHIdmoBqFm4LZjrYPd\/gpoyGIPYVLeA5j6gmwUlJaVAxUlgDGKPBhFODaQG1QgIoqKtr\/6r99wlCYP0EG0BSMOWe\/9JwiA9oxaMWkBHC2ieD2iSk+lR6dOk2QIAjF+EgB\/BqfoAAAAASUVORK5CYII=","width":24}
%---
%[text:image:38d5]
%   data: {"align":"baseline","height":24,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAACgAAAAsCAYAAAAXb\/p7AAADlklEQVR42u1YS0hUYRQejR4UvR+SvaCyWiS2DIoCKWjVYzG2SsYWQ+a8HRwXFkOgqdGLSoSeqyBaJUGLCKGkNpGtgiyScnpYBpaU5au+E+eH03Wu93rvP2OEFw46955z\/u8\/7\/\/3eDQ+4XD4Eui65199AK4d1DEJcBLgfw0wGo2ujkQi1yoqKlY5AFgDqnWw5lpaMxaLrbBkDgaDm7HIEKjTCcjxPqFQqABrdYEGsHaRXaESCAyCXpNFMwwuReDw\/77xusurQGJna0ysPR2K94CnGdQKesnUyu92J5PJaelk4c51Chzcu9dp0O9nkO3yvd\/vnwqlEbzvAf2yoB5sIkwyBt0doJ+0Qbdu2AXyC8UrOVuNQH5Q3IJegfrTfH8ikwC\/A9hjsdaYCQQCG6D4vVj0DShB7+HKXMGaQ\/EFADEGrPhJdn1GAhoZvRDKX4jFTvt8vhlWchSD4D0OGiE5AH9eXl4+PxNF+IoCB8sccyBfreQB8qJWcAC0CYqHeYE2cqEDNTmQvcc6hlC+CnXWq\/PCtTtdeGGr0HNWFz7aeTcr\/eT1eqe41PVWJYxd62zkovwXqQ6Cv8vErm9r8MZNEctLVf9Ph4GwecSOjPSQu8V28e6chmRrFPq28btHJhhSBKDIBH0B726HEDilAWCtsGCx6MmjMNgaHqBkiygPl3UmHE1OrjOEiqoqsqDHGizYxrqGAXCOriL9jJUOoq3lO9UDQItpQGD3PtXZRapFHB51oSchwiWsDWA8Hl8Cpb2svA+WWO4AXJ7Q0Z1IJObq7sUBN\/UQLr0hrHfANSCaQihrobiBf+dC+QOxSNk4MrdEyN1VvRy6T+DdVbOp2wpcCyutN8yDahjtVZ3A4sS2ALwflYxhaK1n0C22QfL8dkuNRYZBlKxxRLj6gg3XNgj+w8beLOriHcv50gocJ8wsfP\/ASgfMDlRs8XzwfGPeThMr2QcpEqFprJmPSoSwSvMYfCcFX6nFlNPEfAGrUuC1GkhxQpspTnTfKysrFxl5qqqqZouy0mU81ZmApB6cp2vKlrFVk+Z7TGRuPOsXRZSNfGYmEO\/ofoXmOiKKS3Ga6wPYeRNxk9Vo49BONAIL1mUdIBa9bxPgn+zMOkAqIXDdQbp1sKAy6uWeyWd0Cyuk5LDh3pTtez\/NSVJqNwbh5kNZB8htkTrP1zHA9dM1nZ07nExmc50ZQGA7M+GxyLden9MA\/OLm\/KKe34xPoKAD7jPkAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:9aeb]
%   data: {"align":"baseline","height":23,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADoAAAA6CAYAAADhu0ooAAAEp0lEQVR42t2a208TQRTG67OJxvv9fiGoD6LGgPiCGo1G\/wljTKDl1pL00RuKIKCIIiKg6ItB8IJ38K4Panz13RcfSBBBQQHRek4ys\/kYpu1uu2132+Sku6eb6X7zmzlz5ux6PEn6lJaWbi0uLu4mGyLrJWvMz8+f4UmnjxA5QhZS7HNZWdnUdNE5hQR9EsLGioqKWuj7kRRbUlJSmS40D4Co4yD+rfAPEdW5rhdKQj4KQQM4J0n0DhjCVW4XuR9oHlV\/J98rSZVsnmuF0nz8oNIsLCxcFQwGp4vf86AjzrhV5D4dTTq+Tr8d0VD95fP5Frpx2L4XAgYlTQpMq+n8DxKm4+0wV6tdJZIo7YWbPwbi26QfqdL5S+H\/7SqqdMPvJE2iOFPOTUEzpM5bpEodUOMWkXs06yb7r6qZEc5dOn\/hKqqQCESiOYkqic4Ff62jRZKg3XCzJ0B8q0akjupzSZU6aZGTl5Q34kZ\/BgKB2ezzer3LOMcNJ5SpSvJIlY7POTWn3QUBpRzEt0QQqYvMzxxNlW7staRJQ3gO0Bw1IdSYz9Qx28Bf57QhuxNu7iSIbzYhclKEpvZ6HElVR5OOl5qkGZEqdcB5p9DMC0OzyYJIXaTuFr4R6rzFTkj3jK1WHDRDarSmdnPAX59qkbkQaU+B\/7IqglM7+g4qVqu5rhzaeeoIqpC2RaVJN52pGfYbdFRlW0iVrr2QcppkFSC+MUxUNSt0AlU6f5JSqpCuGcUtv9+\/JExZ05JQpErf2eC\/mOxIi4v6aRDfEGGdtCJUjeCPhW+Uk5BkCu2xQjNGoQZVWl+30Pk\/4W9I1tzM0RWfeVhFyXysCp0QyaHoPUZtLU\/G3OxWadIfL+Dilt1CMZrTtZuB6qVE7zezdUVnDv0mctlYhKpUHyaFKoR6SzTjEYr\/pVBtTDhNLDZz0m1ydxKrUHWdfiCp+ny+FYmgKUP8sHx8YJamDUK1VDnVtHs5wSFTDeLrLOw34xGqrtf3E0IVgoBRiiwoKJhvlqZNQjEubIKOb7Jr3TQaxeIyF6+sbMFsEKqu2\/ZShQZVmsPJFhqOKrVzxTaaWFTW7SNNCD3IlUI08h2KYXOO63eXpErtrYwnCHWpNDniWqVpsxlUacnLAhDNsa6bWTqaolIQSrFVwei6FxdVGlZ3baY5SNav2KCdVLlYblXkRqB5FnqvOlYKNgWjUJjsTEIZpzbXWIm0d9QCMlfneI\/oFKFKhoZgWs0GIP7zv+qDHu7BeOZVAoSqWZqEM+73+9eaodlpN80ECjXiBwLih87Rnoith4vrgGZlvJEyQUJVqrdNUaULOmRp0U6a8uUMssNo\/BDYBqHDnKlppt21qDTxwQ7vGhywbkbrxBrN1Bsny9DRbFcLxV6vdxad\/3C6UJyryvRrU7OgdfBjPYivcIHIkCYX79BSpZObLqYZkSq\/kicjaqZ04oMcrpS7SGRIzeJIy60JVDk6SZpcbRdDeRr5v2hyU6fbV\/l8VVlXm5lcX0wJsTveYpMVw14PzMOGNBQqE4h+3M8x5hti3UwH64S52y6D0YALA49Z6+P3hCXiDLH2fEsjgd+ZKr9wyRr\/A+UKAPezYlA8AAAAAElFTkSuQmCC","width":23}
%---
%[text:image:47e2]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:1ee7]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:5fd7]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:0e91]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:853e]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:button:165b]
%   data: {"label":"Load Datasheet","run":"Section"}
%---
%[text:image:1226]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:editfield:1bfc]
%   data: {"defaultValue":" 1","label":"i","run":"Nothing","valueType":"MATLAB code"}
%---
%[control:button:5545]
%   data: {"label":"Define CC parameters","run":"Section"}
%---
%[text:image:9563]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[control:editfield:7b1d]
%   data: {"defaultValue":" 0","label":"C_rate","run":"Nothing","valueType":"MATLAB code"}
%---
%[control:button:19bb]
%   data: {"label":"Check Answer","run":"Section"}
%---
%[text:image:86d4]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:editfield:10d7]
%   data: {"defaultValue":0,"label":"Ts","run":"Section","valueType":"Double"}
%---
%[control:button:9291]
%   data: {"label":"Define Sample Time","run":"Section"}
%---
%[text:image:326b]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[control:button:7a00]
%   data: {"label":"Run","run":"Section"}
%---
%[text:image:1520]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:button:6768]
%   data: {"label":"Run Simulation","run":"Section"}
%---
%[text:image:72e9]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:5275]
%   data: {"align":"bottom","height":24,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAACgAAAAsCAYAAAAXb\/p7AAADlklEQVR42u1YS0hUYRQejR4UvR+SvaCyWiS2DIoCKWjVYzG2SsYWQ+a8HRwXFkOgqdGLSoSeqyBaJUGLCKGkNpGtgiyScnpYBpaU5au+E+eH03Wu93rvP2OEFw46955z\/u8\/7\/\/3eDQ+4XD4Eui65199AK4d1DEJcBLgfw0wGo2ujkQi1yoqKlY5AFgDqnWw5lpaMxaLrbBkDgaDm7HIEKjTCcjxPqFQqABrdYEGsHaRXaESCAyCXpNFMwwuReDw\/77xusurQGJna0ysPR2K94CnGdQKesnUyu92J5PJaelk4c51Chzcu9dp0O9nkO3yvd\/vnwqlEbzvAf2yoB5sIkwyBt0doJ+0Qbdu2AXyC8UrOVuNQH5Q3IJegfrTfH8ikwC\/A9hjsdaYCQQCG6D4vVj0DShB7+HKXMGaQ\/EFADEGrPhJdn1GAhoZvRDKX4jFTvt8vhlWchSD4D0OGiE5AH9eXl4+PxNF+IoCB8sccyBfreQB8qJWcAC0CYqHeYE2cqEDNTmQvcc6hlC+CnXWq\/PCtTtdeGGr0HNWFz7aeTcr\/eT1eqe41PVWJYxd62zkovwXqQ6Cv8vErm9r8MZNEctLVf9Ph4GwecSOjPSQu8V28e6chmRrFPq28btHJhhSBKDIBH0B726HEDilAWCtsGCx6MmjMNgaHqBkiygPl3UmHE1OrjOEiqoqsqDHGizYxrqGAXCOriL9jJUOoq3lO9UDQItpQGD3PtXZRapFHB51oSchwiWsDWA8Hl8Cpb2svA+WWO4AXJ7Q0Z1IJObq7sUBN\/UQLr0hrHfANSCaQihrobiBf+dC+QOxSNk4MrdEyN1VvRy6T+DdVbOp2wpcCyutN8yDahjtVZ3A4sS2ALwflYxhaK1n0C22QfL8dkuNRYZBlKxxRLj6gg3XNgj+w8beLOriHcv50gocJ8wsfP\/ASgfMDlRs8XzwfGPeThMr2QcpEqFprJmPSoSwSvMYfCcFX6nFlNPEfAGrUuC1GkhxQpspTnTfKysrFxl5qqqqZouy0mU81ZmApB6cp2vKlrFVk+Z7TGRuPOsXRZSNfGYmEO\/ofoXmOiKKS3Ga6wPYeRNxk9Vo49BONAIL1mUdIBa9bxPgn+zMOkAqIXDdQbp1sKAy6uWeyWd0Cyuk5LDh3pTtez\/NSVJqNwbh5kNZB8htkTrP1zHA9dM1nZ07nExmc50ZQGA7M+GxyLden9MA\/OLm\/KKe34xPoKAD7jPkAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:3626]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:editfield:0c1b]
%   data: {"defaultValue":" 0","label":"i","run":"Section","valueType":"MATLAB code"}
%---
%[control:button:94a9]
%   data: {"label":"Define CV parameters","run":"Section"}
%---
%[text:image:9582]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[control:button:0169]
%   data: {"label":"Check Answer","run":"Section"}
%---
%[text:image:83c3]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:button:0a0f]
%   data: {"label":"Run Simulation","run":"Section"}
%---
%[text:image:093c]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:448c]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:66de]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:4b9b]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:slider:20a6]
%   data: {"defaultValue":1,"label":"ChargingCurrent","max":15,"min":1,"run":"Nothing","runOn":"ValueChanging","step":0.5}
%---
%[control:slider:2779]
%   data: {"defaultValue":0.9,"label":"Slider","max":0.99,"min":0.01,"run":"Nothing","runOn":"ValueChanging","step":0.01}
%---
%[control:button:40c9]
%   data: {"label":"Run Simulation","run":"Section"}
%---
%[text:image:48de]
%   data: {"align":"bottom","height":24,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAACgAAAAsCAYAAAAXb\/p7AAADlklEQVR42u1YS0hUYRQejR4UvR+SvaCyWiS2DIoCKWjVYzG2SsYWQ+a8HRwXFkOgqdGLSoSeqyBaJUGLCKGkNpGtgiyScnpYBpaU5au+E+eH03Wu93rvP2OEFw46955z\/u8\/7\/\/3eDQ+4XD4Eui65199AK4d1DEJcBLgfw0wGo2ujkQi1yoqKlY5AFgDqnWw5lpaMxaLrbBkDgaDm7HIEKjTCcjxPqFQqABrdYEGsHaRXaESCAyCXpNFMwwuReDw\/77xusurQGJna0ysPR2K94CnGdQKesnUyu92J5PJaelk4c51Chzcu9dp0O9nkO3yvd\/vnwqlEbzvAf2yoB5sIkwyBt0doJ+0Qbdu2AXyC8UrOVuNQH5Q3IJegfrTfH8ikwC\/A9hjsdaYCQQCG6D4vVj0DShB7+HKXMGaQ\/EFADEGrPhJdn1GAhoZvRDKX4jFTvt8vhlWchSD4D0OGiE5AH9eXl4+PxNF+IoCB8sccyBfreQB8qJWcAC0CYqHeYE2cqEDNTmQvcc6hlC+CnXWq\/PCtTtdeGGr0HNWFz7aeTcr\/eT1eqe41PVWJYxd62zkovwXqQ6Cv8vErm9r8MZNEctLVf9Ph4GwecSOjPSQu8V28e6chmRrFPq28btHJhhSBKDIBH0B726HEDilAWCtsGCx6MmjMNgaHqBkiygPl3UmHE1OrjOEiqoqsqDHGizYxrqGAXCOriL9jJUOoq3lO9UDQItpQGD3PtXZRapFHB51oSchwiWsDWA8Hl8Cpb2svA+WWO4AXJ7Q0Z1IJObq7sUBN\/UQLr0hrHfANSCaQihrobiBf+dC+QOxSNk4MrdEyN1VvRy6T+DdVbOp2wpcCyutN8yDahjtVZ3A4sS2ALwflYxhaK1n0C22QfL8dkuNRYZBlKxxRLj6gg3XNgj+w8beLOriHcv50gocJ8wsfP\/ASgfMDlRs8XzwfGPeThMr2QcpEqFprJmPSoSwSvMYfCcFX6nFlNPEfAGrUuC1GkhxQpspTnTfKysrFxl5qqqqZouy0mU81ZmApB6cp2vKlrFVk+Z7TGRuPOsXRZSNfGYmEO\/ofoXmOiKKS3Ga6wPYeRNxk9Vo49BONAIL1mUdIBa9bxPgn+zMOkAqIXDdQbp1sKAy6uWeyWd0Cyuk5LDh3pTtez\/NSVJqNwbh5kNZB8htkTrP1zHA9dM1nZ07nExmc50ZQGA7M+GxyLden9MA\/OLm\/KKe34xPoKAD7jPkAAAAAElFTkSuQmCC","width":22}
%---
