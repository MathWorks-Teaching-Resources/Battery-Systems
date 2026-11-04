%[text] %[text:anchor:T_6D13576C] # State of Charge Estimation
%[text] [⇦ Return to the main menu](file:../../MainMenu.m)
%[text] [⇦ Return to the Battery Management System menu](file:../../FunctionLibrary/BatteryManagementSystem.m)
%[text] In a daily basis, we are all used to check the battery level on our device powered by a battery. In some case, having battery means that we are still able to communicate, in other case it can our only way to get back home. In this course, you will learn how to develop the algorithm for a battery state of charge estimator.
%[text]{"align":"center"} ![](text:image:4d39)
%[text] 
%[text:tableOfContents]{"heading":"Table of Contents"}
%%
%[text] This live script is intended to be used with the code visible and output inline. On the **View** tab of the MATLAB Toolstrip, in the **View** section, select **Output Inline**. Alternately, select **Output Inline** using the icon ![live script output inline icon](text:image:94a8) at the top right of the Live Editor pane.
%[text] ![Lightbulb mark](text:image:02c3) Interacting with this live script will build some familiarity with MATLAB as concepts and commands are introduced together. If you need more instruction, consider taking [MATLAB Onramp](https://matlabacademy.mathworks.com/details/matlab-onramp/gettingstarted), a free 2-hour online tutorial that teaches the essentials of MATLAB.
%[text] ![Warning symbol](text:image:0c22)   For an optimal experience, follow the instructions and steps in the given sequence. Proceed to a new section only after completing the preceding one. Some sections depend on variables created in prior sections and they will generate errors if run out of order.
%[text] The ![Try this icon](text:image:75ef)  and  ![Exercise icon](text:image:9fd7) icons refer to two different types of interactive activities that you will find in this script. The ![Try this icon](text:image:536d)  usually indicates an interaction where you will explore the visualization of some concept introduced in this script. The ![Exercise icon](text:image:9419) interactions are designed to challenge your understanding of those concepts and may be used for grading and completion checks by your professor.
%%
%[text] %[text:anchor:H_7DF3E35A] ## Introduction to State of Charge (SoC) Estimation
%[text] 
%[text] The State of Charge (SoC) of a battery is a measure of the remaining capacity of the battery, expressed as a percentage of its total capacity. SoC estimation is crucial for managing the operation and health of battery systems, especially in applications like electric vehicles (EVs) and renewable energy storage. Accurate SoC estimation helps in enhancing battery life, optimizing battery usage, and ensuring safety.
%[text] **Reflect.** Why is accurate SoC estimation important for battery management systems?
%%
%[text] %[text:anchor:H_4F990791] ## Coulomb Counting
%[text] In [BatteryModeling.m](file:../../FunctionLibrary/BatteryModeling.m), we developed a simple equivalent circuit model (ECM) for a lithium-ion battery used in EVs. We noted that the model is limited in its ability to simulate a full car ride because it fixes the voltage and the battery's internal resistance as constant. For a more practical simulation, the voltage and internal resistance should be functions of the battery. The fundamental method to estimate a battery's State of Charge is to monitor the current going through the battery to calculate the amount of charge lost or gained by the battery. The SoC is estimated with the following relationship:
%[text]{"align":"center"} $ \\text{SoC} = \\text{SoC}\_{\\text{0}} -\n \\frac{1}{3600C}\\int i \\, dt \\qquad (1)${"altText":" \text{SoC} = \text{SoC}\_{\text{0}} -  \frac{1}{3600C}\int i \, dt \qquad (1)"}
%[text] where $\\text{SoC}${"altText":"\text{SoC}"} is the current state of charge, $\\text{SoC}\_0${"altText":"\text{SoC}\_0"} is the initial state of charge, $C${"altText":"C"} is the battery capacity in $\\text{A}.\\text{h}${"altText":"A.h"} and $i${"altText":"i"} is the current in $\\text{A}${"altText":"\text{A}"}. With this relationship, the current is negative when the battery is discharging and positive when the battery is charging. In practice, State of Charge estimators are implemented on electronic chips using discrete methods. The continuous relationship $(1)${"altText":"(1)"} can be approximated in discrete math by the following relationship:
%[text]{"align":"center"} %[text:anchor:M_AE2E3601] $\\text{SoC}\_{k+1} = \\text{SoC}\_k - \\frac{T\_s}{3600C}i \\qquad (2)${"altText":"\text{SoC}\_{k+1} = \text{SoC}\_k - \frac{T\_s}{3600C}i \qquad (2)"}
%[text] where $\\text{SoC}^{k+1}${"altText":"\text{SoC}^{k+1}"} is the new State of Charge estimate, $\\text{SoC}^k${"altText":"\text{SoC}^k"} is the previous estimate, $T\_s${"altText":"T\_s"} is the sampling time of the discrete method. $T\_s${"altText":"T\_s"} represents the elapsed time in between two updates of the the State of Charge.
%[text] We are going to implement a Coulomb counting estimator for the same battery cell that was modeling in the [BatteryModeling.m](file:../../FunctionLibrary/BatteryModeling.m) series. 
%[text] ![](text:image:7dc1) **Try.** Load the battery cell data.
  %[control:button:9847]{"position":[1,2]} %[text:anchor:M_318A46C5]
load(fullfile("Data","LiIonCell.mat"))
Datasheet = LiIon.Characteristic
%%
%[text] We can select the sample time that will be used to update the state of charge for the rest of this script. By default, it is set to 1 second, but feel free to explore the impact of the sample time on our state estimator.
%[text] ![](text:image:8de7) **Try.** Select a sample time.
Ts = 1; % Sampling time (s) %[control:dropdown:9878]{"position":[6,7]}

if Ts > 5
    warning("You can continue with this large sample time, but the estimator might fail in some of the scenario considered later in this script.")
end
  %[control:button:116b]{"position":[1,2]}
%%
%[text] Similarly to our work in the [BatteryModeling.m](file:../../FunctionLibrary/BatteryModeling.m) series, we will define a usage scenario for the battery. In this script, we will provide a function [CreateScenario.m](file:../../FunctionLibrary/CreateScenario.m) that creates a usage scenario based on the user's input. The function returns a vector Time, Current, Voltage, and SoC (State of Charge). This SoC represents the real state of charge for the battery.
%[text] ![](text:image:95c0) **Try.** Use the live control below to define a usage scenario for the battery.
TotalTime = 3600;  % Total Time Simulation (s) %[control:slider:6273]{"position":[13,17]} %[text:anchor:M_AB39FA2F]
DischargeType = "Pulsed Discharge";    % Discharge profile (-) %[control:dropdown:6540]{"position":[17,35]}
DischargeCurrent = 1; % Maximum discharge current (A) %[control:spinner:3cc9]{"position":[20,21]}

[Time,Current,Voltage,SoCi] = CreateScenario(FinalTime = TotalTime, SampleTime = Ts, ...
    Type = DischargeType, MaxCurrent = 1, ... % Maximum discharge current (A) %[control:spinner:13ea]{"position":[40,41]}
    AddNoise=true); % Add measurement noise %[control:checkbox:6f2b]{"position":[14,18]}
  %[control:button:5344]{"position":[1,2]}


plot(Time,Current)
if DischargeType ~= "Continuous Discharge"
    ylim([min(Current)-0.05*range(Current) max(Current)+0.05*range(Current)])
end
grid on
ylabel("Current (A)")
xlabel("Time (s)")
xlim([0,TotalTime])
%%
%[text] To implement Coulomb-counting, we need to define two parameters: the initial State of Charge ($\\text{SoC}\_0${"altText":"\text{SoC}\_0"}) and the sampling time ($T\_s${"altText":"T\_s"}). 
%[text] ![Exercise icon](text:image:320f) **Try.** The initial State of Charge is unknown, use the following slider to take a guess at what the initial SoC could be:
SoC0 = 0.6; % Initial State of Charge (0 - 100%) %[control:slider:6ac3]{"position":[8,11]} %[text:anchor:M_3B361077]
%%
%[text] ![Exercise icon](text:image:409f) **Exercise.** Complete the code below to update the State of Charge estimate using [Equation 2](internal:M_AE2E3601).
%%
%[text] ## Help us Improve
%[text] [Share your feedback](<matlab: ShareFeedback>) to help us improve this module.
function SoC_kp1 = UpdateCoulomb(SoC_k,i,Ts,Q)

    % Modify the function body below to implement the equation 2:
    SoC_kp1 = 0;

end

  %[control:button:5cf4]{"position":[1,2]}
CheckUpdateCoulomb(@UpdateCoulomb)
%%
%[text] ![Exercise icon](text:image:77e9) **Exercise.** Complete code to run a simulation over `Time`.
SoC = zeros(size(Time));

% Store initial value of SoC
SoC(1) = SoC0;

% Retrieve battery parameters:
C = LiIon.Capacity;

% Update SoC for 
for k = 2:length(Time)
    % This next line is currently not working, modify it to update the
    % state of charge correctly
    SoC(k) = 0; % Your code goes here
end

% Plot results
figure
plot(Time,SoC,DisplayName="SoC - Coulomb counting");
hold on
plot(Time,SoCi,DisplayName="SoC - Actual")
xlabel("Time (s)")
ylabel("State of Charge (-)")
grid on
set(gca,"YLimitMethod","padded")
CheckCoulombCounting(SoC,SoCi)
%%
%[text] ![](text:image:93b0) **Try.** Re-run this simulation with different [discharge scenario](internal:M_AB39FA2F) and different [initial SoC](internal:M_3B361077).
%%
%[text] ![](text:image:8d35) **Reflect.** Is Coulomb counting a viable option to estimate the State of Charge of a battery without knowing its initial SoC?
%%
%[text] %[text:anchor:H_5CB882E9] ## Kalman filter
%[text] One limitation of Coulomb counting is that it is sensitive to noise in the voltage measurement. A Kalman filter is a mathematical method used to estimate the state of a system from a series of incomplete or noisy measurements. It is named after Rudolf Kálmán, one of the primary developers of its theory. The Kalman filter operates recursively on streams of noisy input data to produce a statistically optimal estimate of the underlying system state.
%[text] The working of a Kalman filter can be broken down into two main steps: prediction and update.
%[text] 1. Prediction: This step projects the current state estimate ahead of time. It uses the system's model to predict the state at the next time step and its uncertainty. This prediction is based on the system's known dynamics, such as its motion or process.
%[text] 2. Update: In this step, the Kalman filter incorporates the new measurement into the predicted state to refine its estimate. The filter calculates a weighted average of the expected state and the latest measurement, where the uncertainties of those estimates give the weights. The result is an updated estimate of the system's state and a reduced uncertainty estimate. \
%[text] Kalman filters are used to estimate the state of charge (SoC) of a battery because they efficiently process noisy and uncertain measurements. Estimating the SoC of a battery is challenging because it cannot be measured directly and must be inferred from other observable quantities like voltage, current, and temperature. These measurements can be affected by noise and other inaccuracies.
%[text] Kalman filters are particularly useful in this context for several reasons:
%[text] - Accuracy: They can provide accurate estimates of the SoC by optimally combining multiple measurements over time, even if those measurements are noisy or incomplete.
%[text] - Real-Time Processing: Kalman filters are suitable for real-time applications because they operate recursively and can process each new measurement as it arrives.
%[text] - Adaptability: They can adapt to changes in the battery's characteristics over time, which is important for accurately estimating SoC throughout the battery's life. \
%%
%[text] ![Exercise icon](text:image:0e9f) **Exercise.**  What metrics can be directly measured in a battery?
CheckMeasurable(...
    Temperature=true,... %[control:checkbox:13a4]{"position":[17,21]}
    Voltage=true,... %[control:checkbox:9dd0]{"position":[13,17]}
    Capacity=false,... %[control:checkbox:82ad]{"position":[14,19]}
    StateOfCharge=false,... %[control:checkbox:4111]{"position":[19,24]}
    Current=true,... %[control:checkbox:0ffd]{"position":[13,17]}
    CycleLife=false) %[control:checkbox:7a3b]{"position":[15,20]}
  %[control:button:2673]{"position":[1,2]}
%%
%[text] We can develop a model for the terminal voltage based on the terminal current and the known parameters of the batteries (Open Circuit Voltage, Internal resistance, Polarization resistance and capacitance), with the following relation:
%[text]{"align":"center"} %[text:anchor:M_031C5DAB] $V\_\\text{Terminal} = \\text{OCV}(\\text{SoC})-\\tilde i\\text{R}\_0 - \\text{V}\_\\text{pol}\\\\${"altText":"V\_\text{Terminal} = \text{OCV}(\text{SoC})-\tilde i\text{R}\_0 - \text{V}\_\text{pol}\\"}
%[text] where $V\_\\text{Terminal}${"altText":"V\_\text{Terminal}"} represents the modeled terminal voltage, $\\text{OCV}(\\text{SoC})${"altText":"\text{OCV}(\text{SoC})"} is the open circuit voltage as a function of the state of charge, $\\tilde i${"altText":"\tilde i"} is the measured current, $R\_0${"altText":"R\_0"} is the internal resistance of the battery and $V\_\\text{pol}${"altText":"V\_\text{pol}"} is the polarization voltage. The symbol $^\\tilde${"altText":"^\tilde"} denotes signals that are physically measured. For example, $\\tilde V\_\\text{Terminal}${"altText":"\tilde V\_\text{Terminal}"} represents the terminal voltage that is measured.
%[text] We can define the model error as:
%[text]{"align":"center"} $V\_\\text{err} = V\_\\text{Terminal} - \\tilde V\_\\text{Terminal}${"altText":"V\_\text{err} = V\_\text{Terminal} - \tilde V\_\text{Terminal}"}
%[text] 
%%
%[text] We now have:
%[text] - Two measurements: $\\tilde i${"altText":"\tilde i"} and $\\tilde V\_\\text{Terminal}${"altText":"\tilde V\_\text{Terminal}"}.
%[text] - A model: $V\_\\text{Terminal} = \\text{OCV}(\\text{SoC})-\\tilde i\\text{R}\_0 - \\text{V}\_\\text{pol}\\\\${"altText":"V\_\text{Terminal} = \text{OCV}(\text{SoC})-\tilde i\text{R}\_0 - \text{V}\_\text{pol}\\"}.
%[text] - An estimate of the error: $V\_\\text{err} = V\_\\text{Terminal} - \\tilde V\_\\text{Terminal}${"altText":"V\_\text{err} = V\_\text{Terminal} - \tilde V\_\text{Terminal}"}. \
%[text] Based on these elements, we are going to develop a Kalman filter to determine the State of Charge of the battery. The first step is to identify the model's unknowns that can not be measured, in our case, we know the internal resistance of the battery, the remaining unknowns are the State of Charge ($\\text{SoC}${"altText":"\text{SoC}"}) of the battery and the polarization voltage ($\\text{V}\_\\text{pol}${"altText":"\text{V}\_\text{pol}"}). We can define the battery state variable as:
%[text]{"align":"center"} $x = \\pmatrix{ \\text{SoC} \\cr \\text{V}\_\\text{pol}  }${"altText":"x = \pmatrix{ \text{SoC} \cr \text{V}\_\text{pol}  }"}
%[text] We define a function modeling the terminal voltage as a function of the battery characteristic ($\\text{OCV}${"altText":"\text{OCV}"},$\\text{R}\_0${"altText":"\text{R}\_0"}), the battery state $x${"altText":"x"} and the electrical current measured $\\tilde i${"altText":"\tilde i"}.
function y = ModelTerminalVoltage(x,i_tilde,OCV,R0)

    % Retrieve Vpol from x
    Vpol = x(2);
    
    % Model the terminal voltage
    y = OCV - i_tilde*R0 - x(2);

end
%%
%[text] %[text:anchor:M_H_71A399BC] In the rest of this script, we will develop a Kalman filter state estimator similar to the one included with [Simscape Battery](https://uk.mathworks.com/help/simscape-battery/ref/socestimatoradaptivekalmanfilter.html).
%[text] %[text:anchor:H_B8B28D3D] ### Initialization
%[text] When we begin implementing a Kalman filter, the filter's initial state of charge and polarization voltage are unknown. Therefore, they need to be initialized. The successive prediction/correction steps should correct our initial guess and converge towards the battery's actual SoC and Vpol.
%[text] ![](text:image:33d1) **Try.** Define the initial State of Charge $\\text{SoC}\_0${"altText":"\text{SoC}\_0"} and polarization voltage$V\_{\\text{pol},0}${"altText":"V\_{\text{pol},0}"}.
SoC0  = 0.8; %[control:editfield:292c]{"position":[9,12]}
Vpol0 = 0; %[control:editfield:0c81]{"position":[9,10]}

if SoC0 < 0.1 || SoC0 > 1
    warning("We recommend that the initial guess for the state of charge be at least 10%.")
end
if Vpol0 < -0.2 || Vpol0 > 0.2
    warning("We recommend an initial polarization voltage of at most 0.2 V (in absolute value).")
end

% Create initial state
x = [SoC0; Vpol0]; % Define the initial battery state
%%
%[text] %[text:anchor:H_F08D37D0] ### Prediction
%[text] In the prediction step, we are computing linearized Jacobian operator of the [battery model](internal:M_031C5DAB)
%[text]{"align":"center"} $H = \\pmatrix{\\frac{d\\text{OCV}}{d\\text{SoC}} && 1}${"altText":"H = \pmatrix{\frac{d\text{OCV}}{d\text{SoC}} && 1}"}
function H = MatrixH(dOCV)
    H = [dOCV -1];
end
%[text]{"align":"center"} $F = \\pmatrix{1 & 0 \\cr 0 & \\exp(-\\frac{T\_s}{R\_\\text{pol}C\_\\text{pol}})}${"altText":"F = \pmatrix{1 & 0 \cr 0 & \exp(-\frac{T\_s}{R\_\text{pol}C\_\text{pol}})}"}
function F = MatrixF(Ts,Rpol,Cpol)
    F = [1 0; 0 exp(-Ts/(Rpol*Cpol))];
end
%[text]{"align":"center"} $G = \\pmatrix{-\\frac{T\_s}{3600Q} \\cr R\_\\text{pol}\\left( 1 - \\exp\\left(\\frac{T\_s}{R\_\\text{pol}C\_\\text{pol} }\\right) \\right)}${"altText":"G = \pmatrix{-\frac{T\_s}{3600Q} \cr R\_\text{pol}\left( 1 - \exp\left(\frac{T\_s}{R\_\text{pol}C\_\text{pol} }\right) \right)}"}
function G = MatrixG(Ts,C,Rpol,Cpol)
    G = [-Ts/(3600*C); Rpol*(1-exp(-Ts/(Rpol*Cpol)))];
end
%[text] Where $\\frac{d\\text{OCV}}{d\\text{SoC}}${"altText":"\frac{d\text{OCV}}{d\text{SoC}}"} is the derivative of the open circuit voltage with respect to the stage of charge, $T\_s${"altText":"T\_s"} is the sample time, $C${"altText":"Q"} is the battery capacity in $\\text{A.h}${"altText":"\text{A.h}"}, $R\_\\text{pol}${"altText":"R\_\text{pol}"} and $C\_\\text{pol}${"altText":"C\_\text{pol}"} are the polarization resistor and capacitor. All of those values can be retrieved from the [constructor datasheet](internal:M_318A46C5).
%[text] The state can be estimated using the following formula:
%[text]{"align":"center"} %[text:anchor:M_67363EBF] $x^{k+1} = Fx^{k}+Gi${"altText":"x^{k+1} = Fx^{k}+Gi"},
%[text] where $x^{k+1}${"altText":"x^{k+1}"} is the estimated state at the next step, $x^{k}${"altText":"x^{k}"} is the current state of the battery.
%%
%[text] ![Exercise icon](text:image:1bcd) **Exercise.** Implement the new state prediction using the [mathematical relation above](internal:M_67363EBF).
function x_kp1 = PredictState(x_k,i,F,G)
    % Update State:
    x_kp1 = F*x_k + G*i;
end

CheckPredictKalman(@PredictState)
%%
%[text] In order to be able to accurately correct this guess, we are need to estimate how "confident" we are in this guess. For that, we need to define the state estimator covariance $P${"altText":"P"}. Just like the battery state $x${"altText":"x"}, this metric is going to be updated at every iteration based on the previous value and the current error. We can update our guess for $P${"altText":"P"} using the following relationship:
%[text]{"align":"center"} %[text:anchor:M_1A13D518] $P^{i} = FP^{k}F^\\top + Q${"altText":"P^{i} = FP^{k}F^\top + Q"}
%[text] While $P${"altText":"P"} represents the confidence in our state estimation, $Q${"altText":"Q"} is a parameter that models the process noise. It represents the how much we expect the battery state to vary in unpredictable ways. If we were to apply the Kalman filter not to battery state estimation but to trajectory tracking, the trajectory of an object could randomly vary based on external factors such as the wind, for example. This $Q${"altText":"Q"} parameter would represent how much random variability we are expecting in the path tracking based on those external factors. In the case of a battery, we are defining a $Q${"altText":"Q"} that represents the random variability of the battery state.
%[text] ![Exercise icon](text:image:6b0a) **Exercise.** Implement the new state estimator covariance using the [mathematical relation above](internal:M_1A13D518).
function P_kp1 = PredictCovariance(P_k,F)
    
    % Define Q
    Q = [1e-4 0; 0 1e-4];

    % Update covariance:
    P_kp1 = 0;
end

CheckPredictCovariance(@PredictCovariance)
%%
%[text] %[text:anchor:H_AB3E7F2D] ### Correction
%[text] In the correction step, we compute a Kalman gain:
%[text]{"align":"center"} $K = (HP\_{i}H+R)^{-1} P\_{i}H'${"altText":"K = (HP\_{i}H+R)^{-1} P\_{i}H'"}
%[text] With $R${"altText":"R"} being the covariance of the measured noise, it represents how much error we expect to be introduced by our measurement. The Kalman gain is then used to update the battery state and covariance as follows:
%[text]{"align":"center"} $x\_{k+1} = x\_{k}+KV\_{err}\\\\\nP\_{k+1} = (I-KH)P\_{k}${"altText":"x\_{k+1} = x\_{k}+KV\_{err}\\ P\_{k+1} = (I-KH)P\_{k}"}
%[text] ![](text:image:7d97) **Try. Define the Kalman gain and correction step for** $x${"altText":"x"} **and** $P${"altText":"P"}
function K = ComputeKalmanGain(P_k,H)
    % Define parameters:
    R = 0.7;

    % Compute Kalman Gain:
    K =  P_k*H' * inv(H*P_k*H' + R);
end

function x_kp1 = CorrectState(x_i,K,err)
    x_kp1 = x_i + K*err;
end

function P_kp1 = CorrectCovariance(P_i,K,H)
    P_kp1 = (eye(2)-K*H)*P_i;
end
%%
%[text] %[text:anchor:H_E550485C] ### Implementation
%[text] Now that all the mathematical functions to implement the Kalman filter are complete and verified, we can implement a State of Charge estimator using a Kalman filter.
%[text] ![](text:image:58b0) **Try.** Explore and run the Kalman filter SoC estimator.
  %[control:button:39fc]{"position":[1,2]}
P0 = [1e-5 0;0 1];

% Declare vector storing all the SoC:
SoC = zeros(size(Time));

% Initialize the Kalman filter
Pk = P0;
SoC(1) = SoC0;
Vpol(1) = Vpol0;
Vp = 0;
xk = [SoC(1);Vpol(1)]; 

for k = 2:length(Time)

    % Compute batteries
    OCV = interp1(Datasheet.SoC,Datasheet.OCV,SoC(k-1));
    R0 = interp1(Datasheet.SoC,Datasheet.R0,SoC(k-1));
    dOCV = interp1(Datasheet.SoC,Datasheet.dOCV,SoC(k-1));
    Rpol = LiIon.Rpol;
    Cpol = LiIon.Cpol;
    C = LiIon.Capacity;

    % Compute Error and matrices:
    Vm = Voltage(k);
    Vt = ModelTerminalVoltage(x,Current(k),OCV,R0);
    Verr = Vm - Vt;

    % Compute matrices:
    H = MatrixH(dOCV);
    F = MatrixF(Ts,Rpol,Cpol);
    G = MatrixG(Ts,C,Rpol,Cpol);

    % Prediction
    xk = PredictState(xk,Current(k),F,G);
    Pk = PredictCovariance(Pk,F);

    % Correction
    if true %[control:checkbox:75ef]{"position":[8,12]}
        K = ComputeKalmanGain(Pk,H);
        xk = CorrectState(xk,K,Verr);
        Pk = CorrectCovariance(Pk,K,H);
    end

    % Store SoC & Vpol
    SoC(k) = xk(1);
    Vpol(k) = xk(2);
end

tiledlayout(2,1)
nexttile
plot(Time,Current)
nexttile
plot(Time,SoC,DisplayName="SoC - Kalman")
hold on
plot(Time,SoCi,DisplayName="SoC - Actual")
legend
hold off
grid on
xlabel("Time (s)")
ylabel("State of Charge (-)")
%%
%[text] **Reflect.** How different is the Kalman filter SoC estimator from Coulomb counting if the correction step is disabled?
%%
%[text] %[text:anchor:H_76C26E00] ## Further Exploration
%[text] %[text:anchor:H_31A7DBDB] ### Link with BatteryModeling
%[text] %[text:anchor:M_H_74F4D3B6] The [CreateScenario.m](file:../../FunctionLibrary/CreateScenario.m) function creates a battery usage scenario, with a certain electrical current profile and resulting terminal voltage. This function relies on the modeling method described in \[BatteryModeling.m\] coupled with a Coulomb counting State of Charge estimator ran with a very small sampling time. Explore this file to gain a better understanding of battery modeling.
%[text] %[text:anchor:H_28E96387] ### 
%[text] %[text:anchor:H_1d15] ### **Kalman filter video series**
%[text] Kalman filters are tools used to estimate the actual state of a system when the measurements are uncertain or indirect. They are particularly useful when you can only get indirect measurements of a system's state or noisy data from different sensors. Kalman filters combine this information to estimate the system's state best. This resource introduces Kalman filters through examples and basic math, helping learners understand how they work. It covers both basic Kalman filters and their nonlinear versions, like extended and unscented Kalman filters. It includes a practical example using MATLAB and Simulink to estimate the states of a linear system.
%[text]{"align":"center"} ![](text:image:22c0) [Link to Kalman Filter video series](https://www.youtube.com/watch?v=mwn8xhgNpFY&list=PLn8PRpmsu08pzi6EMiYnR-076Mh-q3tWr)
%[text] 
%[text] [⇦ Return to the main menu](file:../../MainMenu.m)
%[text] [⇦ Return to the Battery Management System menu](file:../../FunctionLibrary/BatteryManagementSystem.m)
%%
%[text] %[text:anchor:H_8A49D147] ## Helper functions
function CheckUpdateCoulomb(fun)
    s = rand;
    i = rand;
    t = rand;
    q = rand;

    sn = s - t/(3600*q)*i;
    if sn == fun(s,i,t,q)
        disp("Good job! You defined the Coulomb update step correctly")
    else
        warning("The function implementation should be an exact copy of the mathematical equation (2).")
    end

end

function CheckCoulombCounting(SoC,SoCi)
    cc = corrcoef(SoC,SoCi);
    if cc(1,2) < 0.8
        warning("SoC(k) should be replaced with SoC(k-1) in order to update the state of charge based on its previous value.")
    else
        disp("Good job! You modified the line correctly.")
    end
end

function CheckMeasurable(opts)
arguments
    opts.Temperature (1,1) logical
    opts.Voltage (1,1) logical
    opts.Capacity (1,1) logical
    opts.StateOfCharge (1,1) logical
    opts.Current (1,1) logical
    opts.CycleLife (1,1) logical
end

    err = false;
    if ~opts.Temperature
        warning("The temperature can be measured while the battery is operating.")
        err = true;
    end
    if ~opts.Voltage
        warning("The voltage can be measured while the battery is operating.")
        err = true;
    end
    if opts.Capacity
        warning("The capacity can not be measured while the battery is operating.")
        err = true;
    end
    if opts.StateOfCharge
        warning("The State of Charge can not be measured while the battery is operating.")
        err = true;
    end
    if ~opts.Current
        warning("The current can be measured while the battery is operating.")
    end
    if opts.CycleLife
        warning("The cycle life can not be measured while the battery is operating.")
        err = true;
    end

    if ~err
        disp("Good job! The easiest metrics to measure while a battery is operating are its temperature, voltage and current.")
    end
    
end

function CheckPredictCovariance(fun)
    P = rand(2);
    F = rand(2);
    G = rand(2,1);
    Q = [1e-4 0; 0 1e-4];
    
    try
        check = fun(P,F,G) == F*P*F'+Q;
    catch
        check = false;
    end

    if check
        disp("Good job! You define the prediction step correctly.")
    else
        warning("The implementation of the prediction should be identical to the mathematical relation above.")
    end
end


function CheckPredictKalman(fun)
    x = rand(2,1);
    i = rand;
    F = rand(2);
    G = rand(2,1);
    
    try
        check = fun(x,i,F,G) == F*x+G*i;
    catch
        check = false;
    end

    if check
        disp("Good job! You define the prediction step correctly.")
    else
        warning("The implementation of the prediction should be identical to the mathematical relation above.")
    end

end
%[text] [⇦ Return to the main menu](file:../../MainMenu.m)
%[text] [⇦ Return to the Battery Management System menu](file:../../FunctionLibrary/BatteryManagementSystem.m)

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline","rightPanelPercent":40}
%---
%[text:image:4d39]
%   data: {"align":"baseline","height":241,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAoIAAAFBCAYAAADjZM6SAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAMsAAADLAAShkWtsAAH6BSURBVHhe7Z0HmF1V1b\/n9jJ3+mQmZdJ7T0gjFdJIaKETSJAiSO9VEIQPRAQBQUGKShMRBUQRsKFYQMG\/IiCIDctnoQfSJiGF\/V\/vPrP9hrBlxpjsnDtZv+d5n5nMPWeXtX65a88+59ypKCMVhe7CUGGSMFfYVzhcOFk4X\/hksaZ4V76Uf6BUW\/mzYnXxmUJV4bl8Zf6FQqnwovz77\/LaS7li7pVsIft6Jpd5M51Nr0hn0q2pTOrtZCq5IZFIvAN8z894jWM4lnM4lzZoizZt29IHfdEnfTMGxtI2JsbGGBkrY2bszIG5MCeVSqXaUurU+6Rwk\/Bl4WHhR8Ljws+FXwm\/Fn4r\/FH4q\/BP4VXhTWGlsFbY2Abf8zNe4xiO5RzOpQ3aok3apg\/6ok\/6Zgz6PqnKCI3CAGGcMEvYU1gqHCecI1wqXCfcIXxd+IHwE+EJ4ZfCM8JvhN8Lfxb+JrwsvCEsF1qFdYJp+8q\/+TmvcxzHcx7n0w7t0S7t0w\/90S\/9Mw7Gw7gYH+NkvIyb8TMP5sO8VJ1UnTBC4D\/\/IcJZshC7hgVVZXXhqVxl7h+pdGpNKpVcn6\/MrapuqFreraVxWe\/hLcuGTBz8xvh5Y1dO3WvKyl0On2cWnbiHOfCc\/cyhFy81R195pDnps8eZU2460Zz+hZPNWbefZs658wxz3t1nmwvuPddceP9HzMXf\/Ki59FsXmcu+e4m54geXmqt+\/AlzzeOftPA9P+M1juFYzuFc2qAt2qRt+qAv+qRvxrDohN0NY2JsjHHIpMFvMuZuvbu9yRzyxdxq5iSLzTUy139W1lb+ShaSD8vXm4lBWyyICbEhRqr4SYuuKpTe8z4pXC2Q20cF8u8K3kvC74T\/J3xf+Jpwm\/Bp4WMC5x4jHCzsLuwkTBcmC+OF0cIwYaDQV+gpdBMYQ0nICck2+J6f8RrHcCzncC5t0BZt0jZ90Bd90jdjOFtgTIyNMd4vMGbGzhwo0q5oM0fmypyZu75PxlvkY5SwUDhSuFC4XrhH4L3pBYGF2HrhdeFPwtMCr31T+JJwg3C58BHhROFQYW9hjjBT2FGYIIwV8MBgob\/QIjQLDUK1UBDcwoyv\/Juf8zrHcTzncT7t0B7t0j790B\/90v9JAuNhXIyPcT4o\/Fhg\/MyD+TAv5sc8mRPzZv7EgXgQF+KzXfiWgPNGsJ9wdraQva2ypvhkrpB7OZlKrsvkMmtrulW\/xSJpzE6jls86cMbavU\/a0xz6P0vNidcdaxddn\/jex8y1P7uyS8LcmCNzZc7MffaSncy4OWNa+47ss6K2uYbdyLXEipgRu0Ipx28lvIESU2JLjFVbTvzH1KKrRTek3vU+KdwofFdgkU9OWPyzU0G+7hSuFM4QlgizBfJfI3RVMTfmyFyZM3MnBsSCmBAbYkSsiBmxI4b6Prn1xHvSSIHdsFOEa4UHhOeEFcJbwvPCd4RbhIuFE4QDBN6bhgssxLqymB\/zZL7Mm\/kTB+JBXIgPcSJexI34EUfiSVyJL3EuK7GKPiyVSV1VrC7+MFeZeymZTGxs6NmwfNiUIct3OnDGuv3P2Mcc+6mjzEe+co755KOXeRdHynshVsSM2B1w5r5mp8Uz1xHThp51y4kxsSbmxJ4ctOVC5ZcW3feXFt2tK\/s+KbCjwBv\/HwQuV3E5isU5\/4cpGOwYDBF0l7bzIlbEjNgdL+BbYkpsiTGxJubEXt8nOy\/eD\/iFkkUMO1ssYN4R+IXxIeEzwmnCXgK\/kHbl98etIeJF3IgfcSSexJX4EmfiTdyJP3kgH7FQP+GQbD57c7G68Bw7VrXNNcvZ1dvj2F3NkZ843C5cfIsaZcvDriIxJ\/bkgFyQE3JDjshVW862N40RtOhuHf2nRZdcbG+y75MCb+xcrmfxzEKaRfV5wj4Cl+VVYUQBJebEnhyQC3JCbsjR9vo+2V5caWD3ivdG7o1jx+pF4V7hImGxwP9lvQcujIgz8T5IIP7kgXyQF\/JDnsgXedvq4lLUB4pV+XvbHphYPWLq8BX7nLLI3h93+SNd9\/JtuUJOyA05IlcFyRm5I4fkUuCG1q4kLbrx0vZYdO37pMCld3ZLuY+T3+T5LZ\/LQ9yXpIqXyAm5IUfkipyRO3LYFd8nNxW7USzuPifwf5T72r4h8DDEfKGrz79cRV7ID3kiX+5+RPJIPrfYrmxLtpj9SKm29GwqnVo\/eOKg1w48e7+N537pTO\/CQ4k\/5G7xOfubIRMHvU5Oq+pLvy6W8heQ6yjlZSUtuuWnrlh0+b\/DPZQ\/FFjo3iccLXB\/j6o8Re7IIbkkp+SWHJfj+6RPPCBxqvA9gYcaeDiDhzF46lVVviJ\/5JF8klfyS57J93+s\/asbqh6ThcK68XPGvnLMVUfaJ2l9CwulfCGn5HaHeWNfTWVS66obq9mp2T+yQGylRbfrqVyLLv9X+E18lcDtF7sJZXdjt6pDkVNyS47JNTmP+\/vkvxNPvvL\/jE8guFXgnrSsoOp6Iq\/klzyTb\/JO\/jvU4srayt839Wt6bclHFq+\/+ieXexcQSteDXC+94CDT3K\/p9VJd5R+SmSQPCcRJWnS3D5VD0eWyC58vxi9O3Puo90ptPyLX5Jzc4wG8UA7iHjLG\/KTwQUEf5tq+RL7JO\/nHB\/jhParOV+bvaerT7a0PXnaYd6GgbD\/ggea+TcuLVXl+g9jWl1e16G6\/ilvR5f\/C7QIft8NnMKq2b+EBvIAn4nobSpXAR5U8JXiLv2q7Ez7AD\/gCf1ilcsXcs7P2n9HqWxQo2y98pmO+lOezjVKRVYJKi66qvbZ10eX\/wM8EntBTqdoLT+CNbfE++X5iPPwS9Sn7L5Xq3cIX+CNVkU6n75y6aMpK30JAUabutePqbCHLhwqHlBZd1b\/Ttiq6PMzCk84qlU94A4\/ESdwbxp9DU6n+nfDHrRXpbPpN\/myabxGgKHgjmUq+HXkmmLToqt5P26Lo8ldX+AsuKpVPeGN19G1shGcHRd+qVF7hD+tbc8Ytp3gXAYqCN\/AIRgkoLbqq99O2KLr8H+BvMqtUPk0UQr9PdiT1rKoj4Q\/rW9N3VJ8VvkWAovQb1ZcnN0O\/wekbmOr9tC2KLv09En2rUr1H\/OnF0J7sSIyHcalU\/07\/8q1pmd5jTe9hLavOvuN072JA2f7AC72H916NN5xRAkqLrur9tC2KLv19QfiRoH+fVuWEF34s4I3QnuxIjOfzwk8E\/v63SuW0g\/CYgD+sb83CO3Yyww8ZtJHvdzpo5tqLv\/lR7+JA6fqQezyAF0aIJ\/CGM0pA0Z8WXdWm2pZF1\/V3ksD3nxSC\/G1PVSxF7vEAXuAvOaDQnuxIbjz8HfANwtVCH36g2m5F\/vEBfsAXyPrELgRh50\/taPrNb1lbkagwk3aduPrE6471LhaUrge5nrTbxFZyjwfwgvOFM0pAuf606KpQHIpu+\/54M+WjF94R+ODr2YJq+xC5JufkHg+0X1iF9mRHaj+eXgL\/h1gA8Plx\/I1a1fYj8k3eyT8+wA9O1if\/KviOna\/d0QxdPGBjTa\/q1XU96lrnHjJ7\/UmfPc67gFDKl5NvON5IbjfW96hbI7leRc7J\/aZ+cEYJqPb9adHdfhWnouvrjzdT\/hTerwT+WP9lAn9HWdW1NEsgt+SYXJPz9oXUKbQnO5JvPPzNWf7O98+FPwhXCvMEVdcTeSW\/5Jl8k3ff3xy2PnlP4W\/PjheMNwP37LuutnfNqnwpv27s7NGrDzx7P3POnWd4FxdKfCFnB5y1ryGH5JKcklty7Mu9wxkloHz9adHdPhTXottRf9OESwQ+9PpV4U7hWGG0oCovkbPjBHJILskpuSXH76fQnuxIHY2Hh64+KvxUeEv4qnCyMEFQlZ\/IG\/kjj+STvJJf8vx+sj7xFn8fO109xYw6aqjpPb3n6lJj5ZpCVf7tIZMHr1x45C4bj77yg\/b+Mt8CRAkPuSAn5IYckSvJWavkbhU5JJe+HPtwRgmojvrTott1VC5F9z\/pr5\/A3\/XkUszvBT4O6esCb8p7CHqbQ3xELsgJuSFH5IqckTtySC47q9Ce7Ej\/yXiIwweEG4VfC28KDwkfE\/YT+guq+Ih8kBfyQ57IF3kjf+TxP3mPsT7xFv\/OwH1k404aYQbu0Wd9t+ENq3Kl3LrK2uLa\/mP7rZyx\/7S1B56znzn5hhPMx799sXexovz3EFtivPic\/c3MA6bb2JMDckFOyA05an\/P33+KM0pA\/Sf9adEtH5Vz0f1v+uOS9v7Cx4VvC68IfxO+I1wjHCPMFBoE1dYRsSXGRwvcZkDsyQG5ICfkhhy1v\/3gP1VoT3ak\/2Y8XELcS7hI+IZArPhF7VHhswL3b3Pp0bdbr9pyIr7EmXgTd+JPHsgHeSE\/5Ml3ybezsj7xFv\/NhZ2mCWeMNsMOHmh6z+zRWtevdmWmkFmfLWbXN\/Xrtmrk9OEruefwoA8fYI656khz1u2nmUsevNC7yFGutLEhRsSKmBG7EdOHryKWxJTYEmM+5oWYE\/udrur8bl9ncEYJqP+mPy26215dsehu6f5Y9O4mnCHwEQ5cxuG3+mXCL4SvCFwi\/5DAcXz8R3dB5RexIUbEipgROy6REUtiSmyJMU+cE3OO29K7XKE92ZG29Hj4RW6uwANb1wssSvhljs+afVbglzueSOX1RQKXKv+bBcr2IOLDR7kQLxZ7vF+ywCOexJX4brr43tKbG9Yn3uK\/pZlz\/TQz9aIdzNjjh5sh+\/e3n13YNLxhZU2vqtX5Uu7tRCJhKmuLbzf1b1o1eNKglZN3m9i68MhdDPcjHnX5Eeb0z59szvvyWebiBy4wV\/zgUu+iqRxg7MyBuTAn5sYcmeuUPSetHzZ5yJrm\/k2rK2srbUyITU3P6tXEioU1sSOGxJKY+mK9pXFGCagt3Z8W3S2r7bHohuqvUZgsHCScJxDDbwlPCxQFPubr7wKX0B8QbhLYFeDWCHYGpgjDBXYSSkK5irEzB+bCnJgbc2SuzJm5EwNiQUyIDTEiVvwfJ3bEkFgS0xAK7cmOFGo81cI4YR+B\/+8sEr8pcI8vu1f8idIXBT766R6B1y8UuCWEy5v80sgtIn2FOiH03xHfUmLcjJ95MB\/mxfyYJ\/Nl3syfOBAP4kJ8iBPx4nXiRxyJJ3ENIesTb\/EPzYJbZ5mdr9nRLnB2OHWUGXnEEDNo774b+8zqtar76KbldX1qV1Y1lVoL1fm309n0hkQy8U6umF1fqi+tbehV39prSM9VA8cPWDF6p5GrJ+02YdXcpTubXY\/axexx7K5m0Qm7m31OWWT2P2Mfu+g6+LwDzSEfPcgc+j9LzRGXfkAWY4fb++mOu+ZD5oTPHGvhe37GaxzDsZzDubRBW7RJ2\/RBX\/RJ34xh0A4DVrYM6bWKsTFGxsqYGTtzYC7Mibkxx0F79VvHnJk7MSAWxMQXq9A4owRUqP606EbSotuxQvf375QWegv85R12Edjhbp+nJ4UXhH8I7CjwcREszv8isMvAh8hyT9GXBc65QqBIkcOzBZ4sZEeH\/B8pHCosEQ4Q9ha4tL9AmNMG3\/MzXuMYjuUczqUN2qJN2qYP+qJP+mYMjIUPPGZsjJGxMmbGzhyYC3Nq\/\/+POTN3YkAsiEkcFBePOMVlPHmBv2nLw30HCnjiYoH72e4TyD\/3t\/1V4JdI3mNWCu3z\/z3hXoHbSLiyw\/nnCx8WWDzxkASfi8cvpocLhwiLhX0FvLKrwG7aqW1f+Tc\/53WO43jO43zaoT3apX36oT\/6pX\/G8V2h\/f81xsu4GT\/zYD7Mi\/kxT85n3syfOBAP4hIHWZ94i3\/cWXDbLDP3hun2UvT0SyeaKeePs5dFxx433C4ihx40gIWkGbBnH9N\/t96m3y4t6\/rN6b2SRRcPTLRM7b665+Tm1d0nNLV2H9u0snlk0\/Km4Y0rGgfXrwS+52e8xjEcyzmcSxu0RZu0TR\/0RZ\/0zRgmnD7KjomxMUbGyph9c4k7zigBFZc3MC26WnSd4uLJ\/1TsUtQL7IqPEWYI7NAeLJBbnsr+H4HL9XiFS1OfEShe\/GJ0u3CXwI7v\/cKDApf3+esuwPf8jNc4hmM5h3Npg7Zok7bpg77ok74Zw+4CY2JsjJGxluuOUNw8Uq6eRVVC+19O5wvsrnEvMYs57jPmQYlPCFcJ1wpcPv2ccKvAw2d3CyzEeD97WGAxyWVWvvJvfs7rHMfxnMf5tEN7tEv79EN\/9Ev\/3NbCeNpvBDDecpX1ibf4K4rDGSWgyvUNTItuOKknVXFT3DyinlV1RtYn3uKvKA5nlIDSNzBVR1JPquKmuHlEPavqjKxPvMVfURzOKAGlb2CqjqSeVMVNcfOIelbVGVmfeIu\/ojicUQJK38BUHUk9qYqb4uYR9ayqM7I+8RZ\/RXE4owSUvoGpOpJ6UhU3xc0j6llVZ2R94i3+iuJwRgkofQNTdST1pCpuiptH1LOqzsj6xFv8FcXhjBJQ+gam6kjqSVXcFDePqGdVnZH1ibf4K4rDGSWg9A1M1ZHUk6q4KW4eUc+qOiPrE2\/xVxSHM0pA6RuYqiOpJ1VxU9w8op5VdUbWJ97irygOZ5SA0jcwVUdST6riprh5RD2r6oysT7zFX1EczigBpW9gqo6knlTFTXHziHpW1RlZn3iLv6I4nFECSt\/AVB1JPamKm+LmEfWsqjOyPvEWf0VxOKMElL6BqTqSelIVN8XNI+pZVWdkfeIt\/oricEYJKH0DU3Uk9aQqboqbR9Szqs7I+sRb\/BXF4YwSUPoGpupI6klV3BQ3j6hnVZ2R9Ym3+CuKwxkloPQNTNWR1JOquCluHlHPqjoj6xNv8VcUhzNKQOkbmKojqSdVcVPcPKKeVXVG1ife4q8oDmeUgNI3MFVHUk+q4qa4eUQ9q+qMrE+8xV9RHM4oAaVvYKqOpJ5UxU1x84h6VtUZWZ94i7+iOJxRAkrfwFQdST2pipvi5hH1rKozsj7xFn9FcTijBJS+gak6knpSFTfFzSPqWVVnZH3iLf6K4nBGCSh9A1N1JPWkKm6Km0fUs6rOyPrEW\/wVxeGMElD6BqbqSOpJVdwUN4+oZ1WdkfWJt\/grisMZJaD0DUzVkdSTqrgpbh5Rz6o6I+sTb\/FXFIczSkDpG5iqI6knVXFT3DyinlV1RtYn3uKvKA5nlIDSNzBVR1JPquKmuHlEPavqjKxPvMVfURzOKAGlb2CqjqSeVMVNcfOIelbVGVmfeIu\/ojicUQJK38BUHUk9qYqb4uYR9ayqM7I+8RZ\/RXE4owSUvoGpOpJ6UhU3xc0j6llVZ2R94i3+iuJwRgkofQNTdST1pCpuiptH1LOqzsj6xFv8FcXhjBJQ+gam6kjqSVXcFDePqGdVnZH1ibf4K4rDGSWg9A1M1ZHUk6q4KW4eUc+qOiPrE2\/xVxSHM0pA6RuYqiOpJ1VxU9w8op5VdUbWJ97irygOZ5SA0jcwVUdST6riprh5RD2r6oysT7zFX1EczigBpW9gqo6knlTFTXHziHpW1RlZn3iLv6I4nFECSt\/AVB1JPamKm+LmEfWsqjOyPvEWf0VxOKMElL6BqTqSelIVN8XNI+pZVWdkfeIt\/oricEYJKH0DU3Uk9aQqboqbR9Szqs7I+sRb\/BXF4YwSUPoGpupI6klV3BQ3j6hnVZ2R9Ym3+CuKwxkloPQNTNWR1JOquCluHlHPqjoj6xNv8VcUhzNKQOkbmKojqSdVcVPcPKKeVXVG1ife4q8oDmeUgNI3MFVHUk+q4qa4eUQ9q+qMrE+8xV9RHM4oAaVvYKqOpJ5UxU1x84h6VtUZWZ94i7+iOJxRAkrfwFQdST2pipvi5hH1rKozsj7xFn9FcTijBJS+gak6knpSFTfFzSPqWVVnZH3iLf6K4nBGCSh9A1N1JPWkKm6Km0fUs6rOyPrEW\/wVxeGMElD6BqbqSOpJVdwUN4+oZ1WdkfWJt\/grisMZJaD0DUzVkdSTfhWF7sJQYZIwV9hHOFw4WThfuEK4Sfiy8JDwI+Fx4efCr4RfC78V\/ij8Vfin8KrwprBSWCtsbIPv+RmvcQzHcg7n0gZt0SZt0wd90Sd9MwbGwpgY22ECY2XMjH2IwFyYUzkobh4pF89mhEZhgDBOmCXsKSwVjhPOES4VPiPcIXxd+IHwE+EJ4ZfCM8JvhN8Lfxb+JrwsvCEsF1qFdQIx4Sv\/5ue8znEcz3mcTzu0R7u0Tz\/0R7+3C4yD8TCuY4Ulwh4C42b8zIP5MK9ykPWJt\/grisMZJaDK5Q1Mte20vXmyThghsEg6RDhLuFpgQfWowKLLFbyXhN8J\/0\/4vvA14Tbh08LHBM49RjhY2F3YSZguTBbGC6OFYcJAoa\/QU+gmMIaSkBOSbfA9P+M1juFYzuFc2qAt2qRt+qAv+qRvxnC2wJgYG2O8X2DMjJ05UKRd0WaOzJU5M3fmQSyICbFhDNtScXvfioNnRwkLhSOFC4XrhXsEfiF4QWAhtl54XfiT8LTAa98UviTcIFwufEQ4UThU2FuYI8wUdhQmCGMFPDBY6C+0CM1Cg1AtFAS3MOMr\/+bnvM5xHM95nE87tEe7tE8\/9Ee\/9H+SwHgYF+NjnA8KPxYYP\/NgPsyL+TFP5sS8mT9xIB7EhfjEwrfe4q8oDmeUgIrbG+q\/U6d2X1KpxOdqqjMPlIqZH9TX5J4Wnqupzr1QVcr8oVSZ+VNlMf2\/xXz6H5XFzOuFfPrNfC61IptJrc6kk2tTycT6RKLiHeB7fsZrHMOxnBOdm\/5f2qJN2qaPuurcr+iTvhkDY2kbk+6+\/Ofa2v1RmFgw7SewOLpR+K7AzhoLIXbc2KlgkXSncKVwhsBuxGyBRVeN0FXF3Jgjc2XOzJ0YEAtiQmyIEbEiZsSOGBJLYkpsifHWVNzet7b2eBLCSIHdu1OEa4UHhOeEFcJbwvPCd4RbhIuFE4QDBH4hGC6wEOvKYn7Mk\/kyb+ZPHIgHcSE+xIl4ETfiRxyJJ3ElvsR5a8r6xFv8FcXhjBJQ2\/oNld\/Q3rP7Ul3KfKO2JvcLWWz9PZtJrpFF2fqqUnZVj6bi8oH9al6fOK5p2ZzpLa8dsMegt45aMmL52SfssOaK86eZGy\/f2dz12V3Mg3fsYX543z7msW\/sZ5586ADz1HcXm2e\/f7B54cdLzR9\/+gHzl58fZv7xqyPMq78+0ix74UNm5R+OMWv\/cpzZ+PcTLHzPz3iNYziWcziXNmiLNmmbPuiLPumbMVwuY2FMjO3APQetmD2t12uMmbEzB5kLi8\/1stBcI3P9R0Nd\/lcsIvP5FJdCtvfdly3Z3xiBhTg7Crzx\/0HgchWXo9gRu0qgYLBjwAK9XBbncRCxImbE7niBxSIxJbbEmFgTc2JPDsjFltK2ft\/aVFtyPCzC2cVlEcPOFguYdwR2abnUz3vEacJeArvAXfmXkq0h4kXciB9xJJ7ElfgSZxaJxJ34kwfysaVkfeIt\/oricEYJqK3d37t2X1KpxM3VpezjlYX0P+X7t\/O51JoezcVl40d3e23PXfq\/fsLho1dc+dHp5kvX72J+cM\/edtH11m+PNuafJ3ZJmBtzZK7MmbmfetSYdfvs2n\/5hLHd3ujVvfItYpROJdYRM2KXTtsdx668+7K5\/fUTWEDzxs49cuxYsXvFTtZ5Aruy7CirwogCSsyJPTkgF+SE3JAjckXONkehPdmRNnc8XN5n94pfSLg3jh2rF4V7hYuExQIL6HK5B67cRZyJ90EC8ScP5IO8kB\/yRL7I2+bI+sRb\/BXF4YwSUFuyv3\/tvlSVMo+UKjP\/TCYTG\/r2Ki2bPb3l9eNlkXfdpTuZb31pkfndY4eY1S8e610cKe+FWBEzYnf9x3cyLJiJKbElxsSamBP7thyU8+5LZ\/vjJvEPCNzvxiVKHp7gN3l+y+fyEPclqeIlckJuyBG5ImfkjhySS3LaGYX2ZEfq7HjYjWJxxy9zLIy5r+0bAg9DzBc6O39VWJEX8kOeyBd5I3\/kkXx2dlfW+sRb\/BXF4YwSUJvbn919SaUS11eVsk+zY9WjqbiMXb2Lz5zy9te+sJv57U+Wehc1ypaHXUViTuzJQc\/ulW+mU8l11VXZZzKZxGfJVVvONkdx8iQ3mnPp\/IcCu0v3CUcL3N+jKk+RO3JILskpuSXH5PrfKbQnO9L7jYcHJE4VvifwUAMPZ\/AwBk+9qspX5I88kk\/ySn7JM\/n+d7I+8RZ\/RXE4owRUZ\/uzuy+NdfmvVZUyL8vib+XcGS0vf+K8qSu5P27577ru5dtyhZyQm0+cP23V3Jktr1SXsqvIXbf6PPdxxXn3xdff\/gK\/ia8SbhZ2E3iSVtW1RE7JLTkm1+Sc3G+q0J7sSL7x8OQri1s+9udWgXvSePJb1fVEXskveSbf5J38byrrE2\/xVxSHM0pAvV9\/LaVi9iON9fln0unkup2n9Xr5+o\/PWvPco0u8Cw8l\/pC7z16209rZ03u9wsMq3Rryz9ZWZy8g11HKvdqWnuSyC58vxn1lXPLWe6W2H5Frck7u8QBecArtyY7UfjzcQ8aYnxQ+KGzte3hV8RL5Ju\/kHx\/gByfrE2\/xVxSHM0pA+frbv1tD4UeZTPLtA\/YY9PJDX9zTPknrW1go5Qs5JbeLFw1+NZtJrmtuLPyE3EcWeJe2hSe5l4wPlOUz7vYVVNu38ABewBN4I7QnOxLjqRL4qJKnhPbFX7X9Ch\/gB3yBP6xvvcVfURzOKAHVvr\/FpWL62ZFD6t+45VNzN6z76\/HeBYTS9SDXt10zz5B7PIAXIktYbQtP\/kzgCT2Vqr3wBN4I7cmOxHjY\/fmU\/ZdK9W7hC\/xhfest\/oricEYJKPqrLuTSXx7Uv+aN+z6\/q3ehoGw\/4IHBA2qXFYvpu\/FGm0dCiv74eBGVyie8EdqTHYnxXBd9q1J5hT+sb73FX1EczigBZUrF9DN8tItvUaBsv5z4wTGtVaUsu4PBPSnwZ9NUKp\/wRmhPdiTGMyj6VqXyCn9Y33qLv6I4nFECynzw4OFv+RYCinLU0pEr8UhklWCiP\/4Un0rl00QhtCc7knpW1ZHwh6lIZpJm1pWTvQsARcEbqWwqeNHlz6b5FgGKgjfwSGSVYKI\/7qdRqXz6qRDakx2J8TAulerfKfJtIpUwLTv38C4CFKW3eINfFiLPBJP9IGLfIkBR7r9lN\/wY3JMCf1\/1R8JYfqBSifDCjwW8EdqTHcl5lifv+bOPKpXTDsJjwr98a2oHVZu+u\/TyLgSU7Ze+C3pZbzijBJTp3q24zrcIUJTuTUU+MT+4JwWeDOVve\/L9J4XN\/dueqvIXuccDeOH7QpyfGsazG4SrhT6CavsV+ccH+AFf\/N9Tw\/NummF6zWg21f1KZvzJI72LAmX7AQ\/gBTyBN5xRAso01CY3du9WWP\/0Iwd5FwPK9gdekF8Q1os3eBML7knBfY7gMwJ\/wukdgb82MVtQbR8i1+Sc3OMBvFAOnyP4a+EBgf87\/Ju\/UavafkS+yTv5xwf4wf85gmNPGGFqB1bbXaDRRw8zC26d9a4FgtJ1IdfknNzjAbzgXnNGCSiz\/OcFM2l0ijdbs8f8\/hv+8asjvIsDpetD7vEAXpg4KrURb\/A9Rgmo9v25vyzChwnzcTZPC\/yx98uEnQRV19IsgdySY3JNzsl9Of5lET5ImPH\/QviDcKUwT1B1Pc0VyC95Jt\/knfzjg47\/ssi4k0aYph0aTCqXMr1mdjcTzhhtFtz+7mOU8oeckttes7rbXJNzcr\/pcc4oAWXMb4qW6y7ImqaG5EZ+Nn1Sj\/XfvXuRd7GgdD3I9cwpPe0CEA\/gBecLfoZRAsrXX\/u\/NczXLwu84b4q3CkcK4wWVOUlcnacQA7JJTklt+1z3RX+1jA7mncJLGjfEr4qnCxMEFTlJ\/JG\/sgj+SSv5Jc8b\/7fGt75mh3NsIMGmPphtSaVTZrmHRrNyCMGmxmXTfQer8QfcjfyiCE2l+SU3A6VHJNr3\/HgjBJQ\/yr4jpsuyprhA5PvJBMVpqoys37f3Qdu+MG9e3sXEEr58uh9+5j9dx\/4juR4A7km5+R+Uz\/gkcgqwfR+\/fE3kc8Sfii0Ct8SuFz4NeH3wsvC14WPCnsIem9hfEQuyAm5IUfkipyRO3JILskpuSXHcfr71x3p\/cbTLJwqfE\/gnlu+3iHcKzwnvCk8JHxM2E\/oL6jiI\/JBXsgPeSJf5O0egTy2zyt5Jt\/\/TtYn3uK\/KXOun2bGHD3M3jdWbCqYXG3WNE9sNMMOHmgmnzfW3kvmO0\/ZdpATcjNsyUCbK3JG7sghuSSnvvM2xRkloN5T+B1\/e7RgTjg4bXr3SL6TkIVCJpPcOHFM04aPnjbJPPv9g72LCyW+kLMLTp1kyCG5JKe9uyc3kmNy7fMA4JHIKsHU2f4ahQ8Itwl\/FP4p8EbNv+8UHhFeEf4mfEe4RjhGmCk0CKqtI2JLjI8W+NNaxJ4ckAtyQm7IEbkiZ+SOf5NLctoZhfZkR+rseGoELnF\/TuDy9xvCtwUWwiwqWAwTK3ZHHxU+K5wkcEm5l6DaeiK+xJl4E3fiTx7IB3khP+SJfJE38kceySd57YysT7zFvyN2unqKGXPsMNNnfi9TO7ja7i6VehZNj6lNZsj+\/c34U0aamZdP8p6rbHmINTEn9uSAXJATckOOyBU5853bEc4oAeUt\/pvy2uMFc\/U5WTNtfNJUFhMbU8nEO1lZTAwdWLvuiMXDzVduXGjvL\/MtQJTwkAtyQm6GDapbT67IGbkjh+SSnPpyvSl4JLJKMG1uf\/2EQwT+BBn35rC7xJv1\/QJv4LcK7MLweV78Vr9M4FLkVwTuS\/uQsJvAx390F1R+ERtiRKyIGbHjEhmxJKbElhgTa2JO7NkBJBfkhNyQI3JFzjZHoT3ZkTZ3POyScg8Zf0OZJ0u5zPii8KDAwoP44U92SdlB5XI5f+2HePJE6onCIoFLle+3E6WK4sNHuRAvFnv8ksKtB8STuBJf4ky8iTvxJw\/kg7yQH\/JEvjb3SoP1ibf4bw7TL51oHzjov3tv0218gyk2FwyfU1jVu9Lef9ZvYYsZcdhgM\/HM0WbmFZPN\/M\/P9LajvBdiRcyI3YhDB9tYElNiS4yJNTEn9uSAXPja2RycUQLKW\/w74s\/fK5hrzs2ahTNTpmdTcmMyWWFYaORzqY19W6rW7Ta37zsXnTnZ\/Pj+fc3rzx\/lXawo\/z3ElhhffNYUs\/u8fu8Qe3JALiQn7\/SQ3JAjckXOfLnsCDwSWSWYtmR\/Y4TDhMsFnuDjZu51Ak+gsiN1p\/AFgR0pFi7fFXhIgaLA\/bJ\/F3hYgXNvEi4SuB9xL2GKMFxgJ6EklKsYO3NgLsyJuTFH5sqcmTsxIBbEhNgQI2JFzIgdT0V+SSCmxJYYE2vOJfbkgFxsKYX2ZEfakuMZKhwkXCxw+ZHLkDzM91uB3VXuoSTewEMJ7Fb9SmD36m2BhQuft8i51wsXCtyHyeVNdmq5L7OvUCekhHIU42b8zIP5MC\/mxzyZL\/Nm\/sSBeBAX4kOciBdxczEknsSV+BJnPu+Pc4k\/eSAfW0rWJ97iv6VgATPtkglm\/Ekj7L1ovWf3MA2j6uwlSnasMsW03b1qGFFrd7L67dpiLzePPW64mXzuWLvTNe\/G6d62uwLMjTkyV+bM3IkBsaiXmBAbYkSsiFmjxK73nJ42lsSU2G7tBbUzSkB5i\/\/m8Mz9eXPlWVmz\/y4pM2Jg8p1SMWEvPyZlUZJOJ99pqMuvHzO8Yd2BiwabS86eYj\/I+qnvLjYvPf1B7yJHOdHGhhgRK2JG7EYPb1hPLIkpsSXGxJqYE\/tPSg7IhS9HmwMeiawSTFu7v4LAjhaFg3vRbhRY1HCJkh0rdrTYvWIHgPvX7hQoGG7ByI4BxeRJ4QXhHwI7Cjxsw47YXwR2GfgQWRZGFBoWVFcIFKnzhLOF0wR2dFh0HSkcKiwR2HHgRnPup1sgzGmD7\/kZr3EMx3IO59IGbdEmbdMHfdEnfTMGxsIHHjM2xshYGTNjZw7MhTkxN+bIXJkzcycGxIKYEBtiRKyIGUX0BoFYElNiS4y3pkJ7siNt7fEkhJHCnsIpwrUCi2wWiSsEdqxYwHCfGotzdmHJHfA9+eRBBvLPx5n8VSCHLOz5M5Lt8+\/aIO\/cTsGC6Hzhw8IZAg9JHC+wG3y4wM4ul0f3Fdht21XgEiv3y\/GVf\/NzXuc4juc8zqcd2qNd2qcf+qNf+ne\/nLX\/v8Z4GTfjZx7Mh3kxP+a56dxpgzkRH+JEvIgb8SOOxJO4El\/ivDVlfeIt\/qGYe8N0M+OySWbSOWPs5UsWOH0XykJoR1kIDa81lT2KJl1I2YVQtiZrKrsXTE3\/KrtwbJrQYHrOaDZ95\/UyAxf1MUMXD7APQrCgmnD6KHt\/3JQLxpmpF+1gF0zskrHo4s+mcZl09rVT7X1yjGH+zTPMLrfMtE\/SAt\/zM17jGI7lHM6lDdqiTdqmD\/qiT\/pmDMyDMTE2xtg8odGOmbEzh5zMhTkxN+bIXJkzO32cSyyICbFhDL7YhcIZJaC8xX9L0fpU0Tx1X97cemnWnLQ0beZOTZmBvaNFIruILGTYvZL\/fSaXS26UBc66wf1r1s3asef6ww4cZi48Y7K567MLzBMPHmB+86Ol5u9PHWFW\/uEY76KpHGDszIG5MCfmxhyZ65wZLWbIwNr1jfX5DblcaiMxiXb27O6eXewN7JN8Z57EkFgSU2JLjH2x31LgkcgqwRS6v03FTsMIgY+EoGixwOEyHIsp7hti52C5wEKI3bHfCeyYsUhisUXh4QlCihDF7PNt8D2LKy45fVFgB43j2J3g0irncRmby1VckuJeJIog7QLf8zNe4xiO5RzOpQ3aok3apg+3U9e+f8bEcZxHO7TL2JnDSwJzYm7MkbkyZ+ZODIgFMSE2xGhbalt7ZFPFwbOjhIUCvxi03xXjL\/SwiOK+Nh5qeF34k8CuLjtmeAov4SG8w2VRFlF4hq\/4CN\/gqTsFPIYv8B3t8wsCl6pZiD0s8IsB94LiH77yb37O6xzH8ZzH+bRDe7RL+\/TjfgFxvmU8jIvxMU5+UWFOjJ95MB\/mxfyYJ6\/RvtsNJR7EhfjEwrfe4h832PWa\/Zmp9vIoiy8WSdwTx2XQ4YcMMoP362f679bb7jiyoOo2tt7UD62x98ix+KruUzKllkq76GJnLd+Qsw9PZKsyJs2OWz5lkumkYSfD7hjJ9\/yM1ziGYzmHc2mDtmiTtumDvuiTvhkDY2FMjG30h4basTJmxs5CkrmUy6VxZ5SA8hb\/UCx7omCe\/2befOfzOXv58qRD0mbRnJSZOCpp+vZMvlNdSmxMpSrsrheLolRKFkWJ6N\/siBXyqQ211dkNzd0K6wb2q1k\/dmTD2yyo9tt9oDl88XBz9CEjzYkfHGPOOGacOffkCXbRddl5U81VF84w1318J\/P5K+eYL35mvrnnpoXmm7fvYR75yl4WvudnvMYxHMs5nEsbtEWbtE0f9EWf9M0YBslY+IstjI0xMlbrdRk7cwA7J\/nKHPv0SG5kzsydGBALYkJsiJEvdqHAI5FVgil0f5urosD9ckME\/qA8i6R9BC6DssvB7samO3IUKe6R+7nAZSp2M1h0sbPG7gYPT3AJi90Odj74KAp2P4Dv+RmvcQzHcg7n0gZt0SZt0wd90Sd9ux1JxsTY2JFhrIyZsXP5i7kwp3JQ3DxSLp7NCDyQM0AYJ\/C5jewys7vMrvI5wqUC93CyKGPhxi8L7LjxESm\/FLj0z64wT3z\/WeBhCn4hYiHmfkHi1gBiwlf3ywWvcxzHcx7n0w7t0S7t0w\/90S8LQ8bBeBgXl32XCuzeMW7GzzyYD\/MqB1mfeIu\/ojicUQLKW\/zjxuqniualHxfM7x4umJ9\/NW++K4ukOz6RtZeizzkqY47aP2322yVl5uwYLSKHDUiYlubkhh7dkhua6pMb+OspddXJjSy62Fkr5BMbc9nExmyGy9bsSlbYj8shHsD3\/IzXOIZjOYdzaYO2aJO26aOle3IDfdI3Y9hvfsqOibFxqZaxMmbG\/tuH8nYuzMk317jRFpOQCt2fqvwUN4+oZ1WdkfWJt\/grisMZJaC8xV9RHHgkskowhe5PVX6Km0fUs6rOyPrEW\/wVxeGMElDe4q8oDjwSWSWYQvenKj\/FzSPqWVVnZH3iLf6K4nBGCShv8VcUBx6JrBJMoftTlZ\/i5hH1rKozsj7xFn9FcTijBJS3+CuKA49EVgmm0P2pyk9x84h6VtUZWZ94i7+iOJxRAspb\/BXFgUciqwRT6P5U5ae4eUQ9q+qMrE+8xV9RHM4oAeUt\/oriwCORVYIpdH+q8lPcPKKeVXVG1ife4q8oDmeUgPIWf0Vx4JHIKsEUuj9V+SluHlHPqjoj6xNv8VcUhzNKQHmLv6I48EhklWAK3Z+q\/BQ3j6hnVZ2R9Ym3+CuKwxkloLzFX1EceCSySjCF7k9VfoqbR9Szqs7I+sRb\/BXF4YwSUN7irygOPBJZJZhC96cqP8XNI+pZVWdkfeIt\/oricEYJKG\/xVxQHHomsEkyh+1OVn+LmEfWsqjOyPvEWf0VxOKMElLf4K4oDj0RWCabQ\/anKT3HziHpW1RlZn3iLv6I4nFECylv8FcWBRyKrBFPo\/lTlp7h5RD2r6oysT7zFX1EczigB5S3+iuLAI5FVgil0f6ryU9w8op5VdUbWJ97irygOZ5SA8hZ\/RXHgkcgqwRS6P1X5KW4eUc+qOiPrE2\/xVxSHM0pAeYu\/ojjwSGSVYArdn6r8FDePqGdVnZH1ibf4K4rDGSWgvMVfURx4JLJKMIXuT1V+iptH1LOqzsj6xFv8FcXhjBJQ3uKvKA48ElklmEL3pyo\/xc0j6llVZ2R94i3+iuJwRgkob\/FXFAceiawSTKH7U5Wf4uYR9ayqM7I+8RZ\/RXE4owSUt\/grigOPRFYJptD9qcpPcfOIelbVGVmfeIu\/ojicUQLKW\/wVxYFHIqsEU+j+VOWnuHlEPavqjKxPvMVfURzOKAHlLf6K4sAjkVWCKXR\/qvJT3DyinlV1RtYn3uKvKA5nlIDyFn9FceCRyCrBFLo\/Vfkpbh5Rz6o6I+sTb\/FXFIczSkB5i7+iOPBIZJVgCt2fqvwUN4+oZ1WdkfWJt\/grisMZJaC8xV9RHHgkskowhe5PVX6Km0fUs6rOyPrEW\/wVxeGMElDe4q8oDjwSWSWYQvenKj\/FzSPqWVVnZH3iLf6K4nBGCShv8VcUBx6JrBJMoftTlZ\/i5hH1rKozsj7xFn9FcTijBJS3+CuKA49EVgmm0P2pyk9x84h6VtUZWZ94i7+iOJxRAspb\/BXFgUciqwRT6P5U5ae4eUQ9q+qMrE+8xV9RHM4oAeUt\/oriwCORVYIpdH+q8lPcPKKeVXVG1ife4q8oDmeUgPIWf0Vx4JHIKsEUuj9V+SluHlHPqjoj6xNv8VcUhzNKQHmLv6I48EhklWAK3Z+q\/BQ3j6hnVZ2R9Ym3+CuKwxkloLzFX1EceCSySjCF7k9VfoqbR9Szqs7I+sRb\/BXF4YwSUN7irygOPBJZJZhC96cqP8XNI+pZVWdkfeIt\/oricEYJKG\/xVxQHHomsEkyh+1OVn+LmEfWsqjOyPvEWf0VxOKMElLf4K4oDj0RWCabQ\/anKT3HziHpW1RlZn3iLv6I4nFECylv8FcWBRyKrBFPo\/lTlp7h5RD2r6oysT7zFX1EczigB5S3+iuLAI5FVgil0f6ryU9w8op5VdUbWJ97irygOZ5SA8hZ\/RXHgkcgqwRS6P1X5KW4eUc+qOiPrE2\/xVxSHM0pAeYu\/ojjwSGSVYArdn6r8FDePqGdVnZH1ibf4K4rDGSWgvMVfURx4JLJKMIXuT1V+iptH1LOqzsj6xFv8FcXhjBJQ3uKvKA48ElklmEL3pyo\/xc0j6llVZ2R94i3+iuJwRgkob\/FXFAceiawSTKH7U5Wf4uYR9ayqM7I+8RZ\/RXE4owSUt\/grigOPRFYJptD9qcpPcfOIelbVGVmfeIu\/ojicUQLKW\/wVxYFHIqsEU+j+VOWnuHlEPavqjKxPvMVfURzOKAHlLf6K4sAjkVWCKXR\/m6ui0F0YKkwS5gr7CocLJwvnC5+sryncVV3KPdBYV\/xZfU3+mdrq\/HM1VbkXaqvyL9ZV5\/8u379UVcq+UlnIvF7Ip9\/MZdMrctlUazaTejuVSm5IJCreAb7nZ7zGMRzLOZxLG7RFm7Zt6YO+6JO+GQNjaRsTY2OMjJUxM3bmwFyYUzkobh4pF89mhEZhgDBOmCXsKSwVjhPOES4VrhPuEL4u\/ED4ifCE8EvhGeE3wu+FPwt\/E14W3hCWC63COoGY8JV\/83Ne5ziO5zzOpx3ao13apx\/6o1\/6ZxyMh3ExPsbJeBk342cezId5lYOsT7zFX1EczigB5S3+iuLAI5FVgil0f5uqThghsEg6RDgrlUhcw4JKFltPVVVm\/5HJpNak08n18v2q7o2Vywf2rV+2w4gey2ZP7vfGvguGrTxi33Erzz5qmvnYabPNtecvNLdetpe59zMHmG9\/Yal55LYPmB\/eeZh5\/O4PmifvOco8df\/R5tffPNb85lvHmz987yTzl0dPMX\/\/8WnmlZ+eYd74+dlmxVMftvA9P+M1juFYzuFc2qAt2qRt+qAv+qRvxnDJqbMNY2JsjHH2lH5vMuZBferfZA4yl9XMSRaba2Su\/6yvLfyqobbwsHAzMWiLBTEhNsRoW2pbe2RTxcGzo4SFwpHChcL1wj3Cj4QXBBZi64XXhT8JTwu89k3hS8INwuXCR4QThUOFvYU5wkxhR2GCMFbAA4OF\/kKL0Cw0CNVCQXALM77yb37O6xzH8ZzH+bRDe7RL+\/RDf\/RL\/ycJjIdxMT7G+aDwY4HxMw\/mw7yYH\/NkTsyb+RMH4kFciE8sfOst\/oricEYJKG\/xVxQHHomsEkxbuz8K03hhP+HsUiF7W11N\/smqYvbldCq5Lp9Lr+3RVHqLRdKi2UOWH7dk4tqPnz7H3HLZIvPw55bYRdc\/HzvdrHr63C4Jc2OOzJU5M\/eTD51i9pk\/rHXi6J4rWrpXsRu5llgRM2JXXcqye3N2W0yJLTHemgrtyY60tceTFEYK7IadIlwrPCA8J6wQ3hKeF74j3CJcLJwgHCDsJAwXWIh1ZTE\/5sl8mTfzJw7Eg7gQH+JEvIgb8SOOxJO4El\/ivDVlfeIt\/oricEYJKG\/xVxQHHomsEkxbsr8xwmG5TOqq+prCD6sqsy+lkomN\/XrVLJ8ztd\/y45dMXHf1ubuY+69fbJ7+xjHm1SfO9C6OlPdCrIgZsfvUeQvMCUsmrSOmfSW2xJhYE3NiTw7acrGlFNqTHWlLjmeYcLDAIoadLRYw7wi\/FR4SPiOcJuwljBZqBFXnRbyIG\/EjjsSTuBJf4ky8iTvxJw\/kY0vJ+sRb\/BXF4YwSUN7irygOPBJZJZg2t79+wiGFQvrm+pr8c+xY9epetZxdvQtP3MncdfV+5ldfP9q7qFG2POwqEnNiTw7IBTkhN+SIXLXlbHMU2pMdaXPH01Ng94rFMvfGsWP1onCvcJGwWGABXS73wJW7iDPxPkgg\/uSBfJAX8kOeyBd52xxZn3iLv6I4nFECylv8FcWBRyKrBFNn++smfKC2On9vVTH7SnUpt3rBzIErPnHmXHt\/3EuPd93Lt+UKOSE35Ihc1UjOeNiFHJJLgRv\/O6PQnuxInR0Pu1Es7j4n8KAE97V9Q+BhiPlCZ+evCivyQn7IE\/ly9yOSR\/LZ2V1Z6xNv8VcUhzNKQHmLv6I48EhklWB6v\/5aSsXsRxprC8\/yYMPOk\/u+9unzF278f\/d9yLvwUOIPufv0Bbuanaf0ez0jOe1WX\/x1bSl\/AbmOUu5VaE92pPcbDw9InCp8T+ChBh7O4GEMnnpVla\/IH3kkn+SV\/JJn8v3vZH3iLf6K4nBGCShv8VcUBx6JrBJMvv72b26ofCyTSa3bb5fhr9x33YH2SVrfwkIpX8gpud1vwfBXs5Lr7k2Vj5P7yALvUmhPdiTfeHjy9T5hrXCrwD1pWUHV9UReyS95Jt\/knfxvKusTb\/FXFIczSkB5i7+iOPBIZJVgat\/f4obawu+H9m947caLd1\/\/5i\/O8S4glK4Hub7pkj3M0AENrzfWF\/+QzySXtHkChfZkR2o\/Hu4hYwH7pPBBYWs\/Qa2Kl8g3eSf\/+AA\/OFmfeIu\/ojicUQLKW\/wVxYFHIqsEE\/1VV1fm7hnct\/6tu67a17tQULYf8MDQfg3La6vz7LTwmXShPdmRGE+VwEeVPCW0L\/6q7Vf4AD\/gC\/xhfest\/oricEYJKG\/xVxQHHomsEkymqph99tiDJ7T6FgXK9suxB09cW1OV4zPgQnuyIzEedn8+Zf+lUr1b+AJ\/WN96i7+iOJxRAspb\/BXFgUciqwSTOXyfcSt9CwFFOWK\/cavxSGSV2Ijx8OfQVKp\/J\/xhfest\/oricEYJKG\/xVxQHHomsEkz2z6b5FgGKgjfwSGSV2IjxDIq+Vam8wh\/Wt97irygOZ5SA8hZ\/RXHgkcgqwWR+9KXDvYsARfnxXYdvC092JMYzKfpWpfIKf5iKVDZpZl052bsAUBS8kcqmghddX\/FXFAceiawSTGbs0G6rfIsARRk7rKkVj0RWiY0Yz0+jb1Uqr\/CHqUikE6b3zj28iwBF6T2npywEk7oQVGIFHomsEkxmUK\/shgkjuq\/62VeP9C4GlO0PvLDDiObVeAOPRFaJjRgPf6P2J8J4fqBStWkH4TEBf1jfmtqB1abfghbvQkDZfum3sMXUDqoOXnQL+Qrzx+8UvAsARcEbxUL4heDEoTkzfXSePwBvTlg6ce0fvneSd3GgdH3IPR7ACzPEE3iD7zFKjMR4eCqUv0fLQvVqoY+g2n5F\/vEBfsAX\/\/fU8LybZpheM5pNdb+SGX\/ySO+iQNl+wAN4AU\/gDWeUUMpmKsyHDkh7FwGKcuzitCnkwi8E\/\/LlPmbx7JIZ2S9r5u5QuS6RqDBL9hy1+uHPLfEuFpSuB7leuufoVnKPB\/ACnsAbeCSySmzEeNznCP5aeEBgAcC\/+Ru1qu1H5Ju8k398gB\/8nyM49oQRdncQRh89zCy4dda7FghK14Vck3N2AMk\/XnCvOaMElNlxbNKceqguBpV3c5p4Am\/gkcgqwWTe+EY\/y+fP6mYmDMmZcYNyZq\/ple8Maimu7tezuvXUw6es\/\/YXlnoXEEr58p0vHGJOO3zHjZLjNQNbiqvIObnHA3jB+QKPRFaJjdqPx\/1lET5I+G7hF8IfhCuFeYKq64m8kl\/yTL7JO\/nHBx3\/ZZFxJ40wTTs0mFQuZVpmdTcTzhhtFtz+7mOU8oeckltyTK7J+bgT\/28B6HBGCSiz\/OcFc+heaTNhZNLcd23OuyhQth\/wAF7AE3gDj0RWCaZ\/FXzHred0MwsnF00xn7Bf95peWj+sb3FVTVV23d7zhq6+5iMLzZP3HOVdXCjxhZxdc94CQw5rqnLrhvatlMVfaX37XJP7Tf2ARyKrxEa+8bT\/W8PfFO4SnhDeEr4qnCxMEFTlJ\/JG\/sgj+SSv5Jc8b\/7fGt75mh3NsIMGmPphtfaBgeYJjWbkEUPMjMsmeo9X4g+5I4fkkpyS26GSY3LtOx6cUQLqXwuAu6\/KmSljknYX6LaPZ826Z9+7SFC6JuSanJN7PIAX3Gt4JLJKML2n8Dt+fUuLuejwOjN9VN7kswkzd4eCOWh2yewyqbSmV7f8mrrq3Ntzd+y38txjZ2y859MH2PvLfAsQJTzkgpyQG3JEriRnrfMnlVrJIbkkp+SWHJNrnwcAj0RWiY3ebzzNwqnC94T1bV\/vEO4V+CspbwoPCR8T9hP6C6r4iHyQF\/JDnsgXebtHII\/t80qeyfe\/k\/WJt\/hvypzrp5kxxwwzPWc0m2JTweRqs6Z5UqMZtmSgmXzeWHsvme88ZdtBTsgNOSJX5IzckUNySU59522KM0pAvWtBAPdckzOLZqdMZaHCHLFP2jx0Y85sfO7dxyjlDzklt0fsm7a5Juf3fOq9O8J4JLJKMHmL\/6b8\/ou9zQ2nNpqD5pRM\/+5p01yXMvMnFMzB8u\/9ZpU2TBlRWl1blVnXWJdfO3V8y8qjF++w9trzF5rv3nKI+d8fnepdrCj\/PcSWGH\/6gl3NMQdNsLEnB+SCnJAbckSuyBm5I4fkkpz6cr0peCSySmzU2fHUCIuFzwkvCG8I3xZuF1hUfEv4m\/Cq8KjwWeEkgUuPvQTV1hPxJc7Em7gTf\/JAPsgL+SFP5Iu8\/UYgj+STvHZG1ife4t8RO109xYw5dpjpM7+XqR1cbXeXSj2LpsfUJjNk\/\/5m\/CkjzczLJ3nPVbY8xJqYE3tyQC7ICbkhR+SKnPnO7QhnlIB6T+F3\/O3RgrnizIzZaVLS8HTx3nNT5qaLsua5B\/Le45X4Q+7IIbkkp+SWHJNr3\/GARyKrBJO3+HfErz7XYm44rdEctXu1mTwsZ3eXhrRkzG5TinahweJjtymlNaMHVK6sLKTXl4qZ9cP616\/addbAldxz+JmP7mruu+5A8\/jdHzQvPnKyd5GjnGtjQ4yIFTEjdrvNGriKWBJTYkuMd51cWkvMiT05IBfkhNyQI3JFzny57Ag8ElklNtrc8fQUuIfsKoEnS7nM+KLwoMDC41bhK8IPhZeFVcKzwtcFnkg9UVgkcKny\/XaiVFF8+CgX4sVij7\/\/+w2BeBJX4kuciTdxJ\/7kgXyQF\/JDnsgXedscWZ94i\/\/mMP3SifaBg\/679zZN4xtMsblgEqmEqepdae8\/67drixlx2GAz8czRZuYVk838z8\/0tqO8F2JFzIjdiEMH2492IabElhgTa2JO7MkBufC1szk4owSUt\/hvymuPF8wdn8iaw\/ZOm4G9E6ZHt4TZb5eUufqcrPnh7Xl7L5nvPGXbQU7IDTkiV+SM3JFDcklOfedtCh6JrBJM3uK\/Ofz42p7m+lMazcn71piFk4qmf4+Mycj\/YZ5AnTehYPbfqdIsnRctEnedUlq748jSykEtBXYS304kEqaxtvD28AH1q2ZP6bvykEWjW887dobhfsS7r9nfPPrFw8wv7z\/a\/P67J5pXfnqGd9FUDjB25sBcmBNzY47M9bC9x6yfN7X\/muEDG1Y31hVsTGqrsm8PbCmuJlYsrIndkrklG0tiSmyJMbEm5sSeHJALX442BzwSWSU22pLjGSYcLFwscPmRz5\/jo5R+K3xH+LLAU6jAQwnsVv1KYPfqbYGFy48Fzr1euFA4TuDy5kxhtNBXqBNSQjmKcTN+5sF8mBfzY57Ml3kzf+JAPIgL8SFOxIu4uRgST+JKfIkz8eZc4k8eyMeWkvWJt\/hvKVjATLtkghl\/0ggzdPEA03t2D9Mwqs5eomTHKlNM292r+hG1dieLxeKwgweasccNN5PPHWt3uubdON3bdleAuTFH5sqcmTsx6DmtyTRITIgNMSJWxIzYEUNiSUyJ7dZeUDujBJS3+HfEn79XMF+8PGtOXJo208ZHO4bDByTNkj3S5tJTM+Zrn86ZFx7UncNQ\/PahvI05sScH5IKckBtyRK7Ime\/cjsAjkVWCyVv8txT\/uKevefRTPc1t5zSZCw+rM4cvqDI7jyvYS5TsWNVUJu3u1YzRebP7jkVzQNticen8kjlwdumdXadWtU4fXbVieL\/KlX2aC60NNdm389nUhmQy8Q47Ys0NxbUD+9S2jhvWtGrWxN4rFs0ZsnrJnqNWnXrYjrK4mmkuPHEnc8mps80nzpxrrvrwLnbRdf2Fu5mbL9nD3HLZIvPFT+5jvvyp\/ez9dF\/\/7GLz0M1LLHzPz3iNYziWcziXNmiLNmmbPuiLPumbMcyc2HvleBkTY2OMjJUxM3bmwFyYE3NjjgfsXLWeOTN3YkAsiAmxIUbEipgRO2JILIkpsSXGvthvKfBIZJXYaGuPJymMFPYUThGuFfhoEu5VWyGwY8UChvvUuPeQS5hfaIPv2eXiQQY+8JqPM\/mrwL1uG4WVwj8ELlU\/Kbg2WCRdI7AgOl\/4sHCGwEMSxwsfEg4XDhG4PLqvwG7brgKXWLlfjq\/8m5\/zOsdxPOdxPu3QHu3SPv3QH\/3SP+P4rsC4GB\/jZLyMm\/EzD+bDvJgf89x07rTBnIgPcSJexI34EUfiSVyJL3HemrI+8Rb\/UMy9YbqZcdkkM+mcMfbyJQ8usNvVY8cmUz+81lT2KJp0IWUXQtmarKnsXjA1\/avswrFpQoO9363v\/F5m4KI+dnHEgxAsqCacPsreHzflgnFm6kU72AUTu2QsuvizaVwmnX3tVHufHGOYf\/MMs8stM+2TtMD3\/IzXOIZjOYdzaYO2aJO26YO+6JO+GQPzYEyMjTHycAZjZuzMISdzYU7MjTkyV+bM3DmXWBATYsMYfLELhTNKQHmL\/+bwzP15+8DB2UdmzJ47p8ygPgmTSVeYMUOTZq+5KXPGERlz\/QVZ862bc+Z3DxfM6qf87SjvhVgRM2J33flZc\/rhaRtTYkuMiTUxJ\/bkgFz42tkc8EhklWDyFv9QvPilPuan1\/Uy91\/c3V6+5MGF4xZVm31nVtoHGQb1ypiqYrQQ6labMgN7ZuzH28yURdL8iQWz57Si2W9Wpf3MuyWyiDpkfpUQfc9lUllMmgN3Lpl9ZpbW7z69evVusuhaOLmqdcHkUuu8iVWtcyaU1swaV7VqR1mQTRlZtWLisNJK4Ht+xmscw7Gcw7m0QVu0Sdv0QV9R\/9EY+J4xMTbGuMvEoh0zY2cOTXUpOyfmxhyZK3Nm7sSAWBATYkOMfLELBR6JrBIbbevxsDs2SlgoHCm03xX7keDuR+ShhteFPwlPC+yYcc\/b\/QK7ZF8UuCzKIurzbV9vE1hQcan0TuFLArtoPDFL+18TuFTNQuxhgd21RwTuseMr\/+bnvM5xHM95nE87tEe77h48+nP9A+NhXIyPcbKjx5wYP\/NgPsyL+TFPXqN9txtKPIgL8SFO21LWJ97iHzfY9Zr9mal2Ecbii0USH3w8+kNDzfBDBpnB+\/Uz\/XfrbXfLWFB1G1Nv6ofW2HvkagZUmeo+JVNqqbSLLnbW8g05+\/BEtioT7bjlUyaZTho+KBT4np\/xGsdwLOdwLm3QFm3SNn3QF33SN2NgLIyJsTFGxsqYGTtzYC7lcmncGSWgvMV\/S9EqC5in7sube6\/JmcvPyJhjDkyb+dOkePZO2B2r2qqE3b2aMyVld7JYLF55VsZ86Yqs+cGt0a7iW0923cvOzI05MlfmzNyJwVKJBTEhNsSIWBEzYkcMiSUxJbbE2Nf2lgKPRFYJJm\/xjxt\/\/2pf88Jtvc2Tn+1lHrmyh10k3f7hJnPdyY3msg\/Vm\/OW1poT96kxhy2osgsqLptOG5m398iNH5wzo\/tnzfC+WbvoYmetpVv0wEtjTcruuFXmkyaXSZgk75EC3\/MzXuMYjuUczqUN2qJN2qYP+qJP+mYMjIUxMTbGyFgZM2NnDsyFOfnmGjfwSGSV2Chu4\/l3ygiNwgBhnDBLYDdsqcBl1XOES4XrBBZmLNy4N44dNz4i5ZfCMwIPSvxe+LPAwxTcX8dCbLnA34JeJxATvvJvfs7rHMfxnMf5tEN7tEv79EN\/9Ev\/jIPxMC7GxzgZL+Nm\/MyD+TCvcpD1ibf4K4rDGSWgvMU\/FMueKJjnv5k3j9ySs5cveXDhtMPS5qDdUmbnySkztH\/SVJeihVBzQ8IM6ZcwE0dFC0d2xPisu5OWps1HjsnYxdGNF2XNXZ\/MmQdvyNn74x67M2+e\/EreLpie\/XreLrr4s2l\/eaRg\/vHDgnn1sYIdw8pfFM3ap6MnaYHv+RmvcQzHcg7n0gZt0SZt0wd90Sd9MwbmwZgYG2Pk4QzGzNiZQ\/fGaE7MjTkyV+bM3DmXWBATYsMYfLELBR6JrBJM3uKvKA48ElklNorbeFTxlPWJt\/grisMZJaC8xT9ucGn0pR8X7L1wP\/9qtHDkg49vvTRrrj0vay45OWPOPCJjjj4wWkTuOjNlZk1MmmnjkmaSLL7GDUuaUYOTdtHFzlqfHtEDL93qufk9YUrFCpPLVphkMoLv+RmvcQzHcg7n0gZt0SZt0wd90Sd9MwbGwpgYG2NkrIyZsTMH5lIul8bxSGSVYPIWf0Vx4JHIKrFR3MajiqesT7zFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RGcRuPKp6yPvEWf0VxOKMElLf4K4oDj0RWCSZv8VcUBx6JrBIbxW08qnjK+sRb\/BXF4YwSUN7irygOPBJZJZi8xV9RHHgkskpsFLfxqOIp6xNv8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxUdzGo4qnrE+8xV9RHM4oAeUt\/oriwCORVYLJW\/wVxYFHIqvERnEbjyqesj7xFn9FcTijBJS3+CuKA49EVgkmb\/FXFAceiawSG8VtPKp4yvrEW\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbBS38ajiKesTb\/FXFIczSkB5i7+iOPBIZJVg8hZ\/RXHgkcgqsVHcxqOKp6xPvMVfURzOKAHlLf6K4sAjkVWCyVv8FcWBRyKrxEZxG48qnrI+8RZ\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEhvFbTyqeMr6xFv8FcXhjBJQ3uKvKA48ElklmLzFX1EceCSySmwUt\/Go4inrE2\/xVxSHM0pAeYu\/ojjwSGSVYPIWf0Vx4JHIKrFR3MajiqesT7zFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RGcRuPKp6yPvEWf0VxOKMElLf4K4oDj0RWCSZv8VcUBx6JrBIbxW08qnjK+sRb\/BXF4YwSUN7irygOPBJZJZi8xV9RHHgkskpsFLfxqOIp6xNv8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxUdzGo4qnrE+8xV9RHM4oAeUt\/oriwCORVYLJW\/wVxYFHIqvERnEbjyqesj7xFn9FcTijBJS3+CuKA49EVgkmb\/FXFAceiawSG8VtPKp4yvrEW\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbBS38ajiKesTb\/FXFIczSkB5i7+iOPBIZJVg8hZ\/RXHgkcgqsVHcxqOKp6xPvMVfURzOKAHlLf6K4sAjkVWCyVv8FcWBRyKrxEZxG48qnrI+8RZ\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEhvFbTyqeMr6xFv8FcXhjBJQ3uKvKA48ElklmLzFX1EceCSySmwUt\/Go4inrE2\/xVxSHM0pAeYu\/ojjwSGSVYPIWf0Vx4JHIKrFR3MajiqesT7zFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RGcRuPKp6yPvEWf0VxOKMElLf4K4oDj0RWCSZv8VcUBx6JrBIbxW08qnjK+sRb\/BXF4YwSUN7irygOPBJZJZi8xV9RHHgkskpsFLfxqOIp6xNv8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxUdzGo4qnrE+8xV9RHM4oAeUt\/oriwCORVYLJW\/wVxYFHIqvERnEbjyqesj7xFn9FcTijBJS3+CuKA49EVgkmb\/FXFAceiawSG8VtPKp4yvrEW\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbBS38ajiKesTb\/FXFIczSkB5i7+iOPBIZJVg8hZ\/RXHgkcgqsVHcxqOKp6xPvMVfURzOKAHlLf6K4sAjkVWCyVv8FcWBRyKrxEZxG48qnrI+8RZ\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEhvFbTyqeMr6xFv8FcXhjBJQ3uKvKA48ElklmLzFX1EceCSySmwUt\/Go4inrE2\/xVxSHM0pAeYu\/ojjwSGSVYPIWf0Vx4JHIKrFR3MajiqesT7zFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RGcRuPKp6yPvEWf0VxOKMElLf4K4oDj0RWCSZv8VcUBx6JrBIbxW08qnjK+sRb\/BXF4YwSUN7irygOPBJZJZi8xV9RHHgkskpsFLfxqOIp6xNv8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxUdzGo4qnrE+8xV9RHM4oAeUt\/oriwCORVYLJW\/wVxYFHIqvERnEbjyqesj7xFn9FcTijBJS3+CuKA49EVgkmb\/FXFAceiawSG8VtPKp4yvrEW\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbBS38ajiKesTb\/FXFIczSkB5i7+iOPBIZJVg8hZ\/RXHgkcgqsVHcxqOKp6xPvMVfURzOKAHlLf6K4sAjkVWCyVv8FcWBRyKrxEZxG8+\/U0ZoFAYI44RZwp7CUuE44RzhUuEzxUzmnmI2+93KXO7J6kLh2ap8\/jfy\/e8rs9kX5bW\/5DOZvwmvFDKZZbl0enk2lVqVTqVaU8nk28lEYoO0YfjKv\/k5r3Mcx3Me59MO7dEu7dMP\/dGv8FXG0TYexnWssETYQ2DcjJ95MB\/mVQ6yPvEWf0VxOKMElLf4K4oDj0RWCSZv8VcUBx6JrBIbbevx1AmjhIXCkcKFwvWlXO7hUj73lCy2\/sZCTBZmG2UB1lpXWVzZo7b2jaHdm9\/YoW\/f13ceOuSNvcaPW7F0xykrTp43x5y3x27m4\/vtY65dcpD5whGHmduPOsJ86eijzFePO9rcd8Kx5hsnnWAeOvUk853TTzHfP+t086NzzjSPnXu2eeL8c80vP\/oR8\/RFF5jnLrnIfuXf\/JzXOY7jOY\/zaYf2aJf26Yf+6Jf+z919V8N4GBfjmz106LId+vZ5Xcb9JuNnHsyHeTE\/5ikLyl8x70QicUNbHIgHcSE+xGlbyvrEW\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbLS1x5MQRgrs3p0iXFvMZh8R\/pxOJtdk0+k1TVVVy0b16vXq\/JEj3zhy5ozVH5HF3FWLDzC3HXm4eeDkE+xCjMVZV4X5MU\/my7yZP3FYMHLEstEtvV6T+LwpcVpLvIhbKZv9PnFsiydxJb7EeWvK+sRb\/BXF4YwSUN7irygOPBJZJZi8xV9RHHgkskpstCXHM1Q4SLi4kMl8szKb\/at8\/05jqfTmuD69X9tnwvi3zt51gfn0koPM\/SceZ574yIe9CyPFD\/EibsSPOO47Yfzy8X36vE58ibPE+y\/Enfi35YF8bClZn3iLv6I4nFECylv8FcWBRyKrBJO3+CuKA49EVomNNnc8PYUDEonEp0q53M8zqVRrXbH41tSBA147etbMNVceuL\/52gnH\/etSq7J1Ic7E+5MSd+I\/beDAN2qLxeXkhfyQJ\/LVlrfNkfWJt\/grisMZJaC8xV9RHHgkskoweYu\/ojjwSGSV2Kiz46kRFsvi4m5ZWPCwResOffq8fMKcnVd87vAPmJ908cu35Qp5IT8nzp29ckLfPjzoskby9\/f6YpEHWha35bUzsj7xFn9FcTijBJS3+CuKA49EVgkmb\/FXFAceiawSG73feJqL2ezZ9ZWVv+ShhvF9er9y9sIFq+89\/ljvokMpD8jf2bsuXLNDn96vkteGUump6nz+w+Q7SrtX1ife4q8oDmeUgPIWf0Vx4JHIKsHkLf6K4sAjkVViI9949q4vlX6QSibXzx0+7BXuSXvqwvO9iwqlvCGv5HfeiOGvSb43NFRV\/pD8RzZ4l6xPvMVfURzOKAHlLf6K4sAjkVWCyVv8FcWBRyKrxEbtx3NAZS77dP\/GxmUX77VoIx+f4ls8KF0T8n3JPnsZ8o8P8ENkCyvrE2\/xVxSHM0pAeYu\/ojjwSGSVYPIWf0Vx4JHIKrER46kqZLN3tdTXLePjS3yLBGX7Ah+01Ne\/WZXLfQV\/tPlEF4LK++OMElDe4q8oDjwSWSWYvMVfURx4JLJKbGRKudwzB0+e1OpbECjbNwdPmby2Kp\/\/NT6xZvEVf0VxOKMElLf4K4oDj0RWCSZv8VcUBx6JrBIbmX0n7LDStwhQFNh\/4g6r8Yk1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIPHzayd4FgKIA\/sAn1iy+4q8oDmeUgPIWf0Vx4JHIKsHkLf6K4sAjkVViI3P3sR\/yLgAUBfAHPqlIZpJm1pWTvQsARcEbqWwqeNH1FX9FceCRyCphlM8mzC9uavEuABQFbxRyidgtBId3777GtwBQFBjRs8dafFKRSCVMy849vIsARekt3uCXheh9JZi8xV9RHHgkskoYpVMV5gO7VHkXAYpyqHgjl4nfQrBXIb9uVM+ea+45\/hjvQkDZPvnqcceYUb16vt1T\/IFPrFlqB1Wbvrv08i4ElO2Xvgt6WW84o4RSIV9h\/vidgncBoCh4o1gI60mRmTg0Z47eQxeDyrs5Zs9q6w08ElklNjIjKotmTFVpYzKReOeQHaes\/96Zp3kXBsr2AfnHB\/hhdFVpA\/7AJ9Ys826aYXrNaDbV\/Upm\/MkjvYsCZfsBD+AFPIE3nFFCKZupMB86IO1dBCjKsYvTppALvxD8y5f7mMWzK83YgVlz+4ebvIsCZfsBD+CFxbNL1ht4JLJKbGS+NnaE2aWhzvTL58zE2pq1LAD2HDtmLX+j1rdQULom5HvRuDF2AYgP8AO+wB\/4xJrFLQDGnjDC1A6strtAo48eZhbcOutdCwSl60KuyTm5xwN4wb3mjBJQZsexSXPqoboYVN7NaeIJvIFHIqsE078WAJ8\/q5uZMCRnJg3NmetPaTQvf63vuxYISteFXJNzco8H8IJ7DY9EVomNzLfGj7Kc17+33R0cWMybmXW1G\/tVV61srq5a+4GpO67\/3OGHehcPSnnz+SMONYdOm7qRPPeVfJN38o8P8IPzBj6xZmm\/IIBxJ40wTTs0mFQuZXrN7G4mnDHaLLj93cco5Q85Jbe9ZnW3uSbn5H7T45xRAsos\/3nBHLpX2kwYmTT3XZvzLgqU7Qc8gBfwBN7AI5FVguldCwK49ZxuZuHkoinmE2bJ3JK5+6PN5rWvv\/sYpfwhp+R2ybySzTU5J\/ebHodHIqvERv8q9o6PDuhjptdWm0wiYabUVJmZ9bXrB9RUryhkMuvnDB+29tzddjVfPe5o78JCiTfkjfzNGz5sneRzA3klv+SZfJN38r+pJ\/CJNcumhd+x8zU7mmEHDTD1w2pNKps0zTs0mpFHDDYzLpvoPV6JP+Ru5BFDbC7JKbkdKjkm177jwRkloP61ALj7qpyZMiZpd4Fu+3jWrHv2vYsEpWtCrsk5uccDeMG9hkciqwTTewq\/49e3tJiLDq8z00flDU8X7zalaK4+vsE8\/ple3uOV+EPuyCG5JKfklhyTa9\/xgEciq8RG7yn6jrtGDzPH9OphxleVTEoWCXydW19rptTXrupZqlxdzGbWTxnQv\/XonWaZTx10oPnO6ad4Fx\/KtoF8kBfyQ56K2ex68jaloW4VeWyfV\/JMvn0+AHxizeIr\/psy5\/ppZszRw+x9Y8WmgsnVZk3zxEYz7OCBZvJ5Y+29ZL7zlG0HOSE3w5YMtLkiZ+SOHJJLcuo7b1OcUQLqXQsCuOeanFk0O2UqCxXmiH3S5qEbc2bjc+8+Ril\/yCm5PWLftM01Ob\/nU+\/dEcYjkVWCyVv8N+X3X+xtbji10Rw0p2T6d0+b5rqU2WNq0VxyRL154NLu9l4y33nKtoOckJtLPlhnc0XO+knuyOFnJZfk1HfepuCRyCqxkbfwb8q9Y4abc\/v1Ngsb6kzvfM5UpVJmQnW0MNy5vm7dmIba5XX5\/NqqXG7dmJaW1ftPnLDh3N13NVxS\/sFZp3sXKsqWgfgSZ+JN3Il\/VT63jnyMlryQH\/JEvsgb+SOP5JO8+vK9KfjEmsVX\/Dtip6unmDHHDjN95vcytYOr7e5SqWfR9JjaZIbs39+MP2WkmXn5JO+5ypaHWBNzYk8OyAU5ITfkiFyRM9+5HeGMElDvKfyOvz1aMFecmTE7TUoani7ee27K3HhR1jz3QN57vBJ\/yN1NkkNySU7J7RVnZGyufccDHomsEkze4t8Rv\/pci7nhtEZz1O7VZvKwnN1dGtKSMfvNqjTnH1Jn7ji3yTxxve4chuLJz\/ayMSf25IBckBNyQ47IFTnzndsReCSySmzkLfwdceeoYfYesn2bGs3YUqWplAVG91zWTKqusovD+cLUhrpVQ2trllfnsm\/n0ukNfevqWmcMHtR66LSp5rw9djOfWXqwvVT5o3PO9C5wlAjiw0e5EC8Wex+YtqOZMWhQa5\/6ujXElfgSZ+JN3Ik\/eSAf5IX8kCfyRd58+ewIfGLN4iv+m8P0SyfaBw76797bdBvfYIrNBcPnFFb1rrT3n\/Vb2GJGHDbYTDxztJl5xWQz\/\/Mzve0o74VYETNiN+LQwTaWxJTYEmNiTcyJPTkgF752NgdnlIDyFv9Nee3xgrnjE1lz2N5pM7B3wvToljD7zk+ZK8\/Kmh\/enrf3kvnOU7Yd5ITcXHV21uaKnJE7ckguyanvvE3BI5FVgslb\/DeHH1\/b0z5wcPK+NWbBpKLp3yNjMvJ\/eGS\/rNl1StEcv1e1ueKYBvPVC5vNz2\/oZf7+VX0YpbMQK2JG7IjhcRJLYkpsiTGxJubEnhyQC187mwMeiawSG3kL\/+Zw8\/DB5px+vc2S7k1mRm216ZvPmYS035LLmR2qSmanuhqzS32dmd9QZ6bX160aXVe7ondVaVUpm12XTibfaaoqrR3Zs+fqnYcOaV08eeLG4+fsbC7Yc3d7efP2o44w9594nPnuGaean553jnn2fz7qXTTFHcbN+JkH82FezI95Ml\/mzfyJQ1NV1VriQnyIE\/EibvMa6t4hjsSTuBJf4txH4k3ciT95IB++PG0O+MSaxVf8txQsYKZdMsGMP2mEGbp4gOk9u4dpGFVnL1GyY5Uppu3uVcOIWruT1W\/XFnu5eexxw83kc8fana55N073tt0VYG7MkbkyZ+ZODIhFvcSE2BAjYkXMiB0xJJbElNhu7QW1M0pAeYt\/R\/z5ewXzxcuz5sSlaTNtfLRjOHxA0hy8e8pcemrGfO3TOfPCg7pzGIrfPpS3MSf25IBckBNyQ47IFTnzndsReCSySjB5i\/+W4h\/39DWPfqqnue2cJnPhYXXm8AVVZudxBXuJkh2rmsqk3b2aOSZvd7JYLF58RL256Yxu5hsf6253Ff\/chS87MzfmyFyZM3M\/Ye9qs7\/EgpgM6Z2xMSJWxIzYEUNiSUyJLTH2tb2lwCORVWIjb+HfUjws3CgLkosG9DXHtPQwe3VrsA+gsEgsJJN2x4oFDPepsYiZV19rP7IE5jTUrZ9WX9c6rqFu+eCa6pW9SpWr6\/P5tTy0kkgkDLthtYXC271qa9YM7tZt9Q59+7TuJIuoPceNffuQqTuaY3feyZw0d445df48c+bCXexDEufLguuivfY0H9t3b\/OJ\/fc1Vx64v7nm4MV2t+2GDyy1l1jP2XWh\/cq\/+TmvcxzHcx7n0w7t0S7t0w\/90S8fwcI4Jsh4GBfjY5yMl3EzfubBfJgX82OezNfNnTgQD+JCfIgT8SJuxI84Ek\/iSnyJsy\/+Wwp8Ys3iK\/6hmHvDdDPjsklm0jlj7OVLHlzou1AWQjvKQmh4ransUTTpQsouhLI1WVPZvWBq+lfZhWPThAbTc0az6Tuvlxm4qI9dHPEgBAuqCaePsvfHTblgnJl60Q52wcQuGYsu\/mwal0lnXzvV3ifHGObfPMPscstM+yQt8D0\/4zWO4VjO4VzaoC3apG36oC\/6pG\/GwDwYE2NjjM0TGu2YGTtzyMlcmBNzY47MlTmz08e5xIKYEBvG4ItdKJxRAspb\/DeHZ+7P2wcOzj4yY\/acnTKD+iRMJl1hxgxNmr3mpMzph2fM9RdkzbduzpnfPVwwq5\/yt6O8F2JFzIjddednzWmHpW1MiS0xJtbEnNiTA3Lha2dzwCORVYLJW\/xD8eKX+pifXtfL3H9xd3v5kgcXjltUbfadWWkfZBjUK2OqitFCqFttygzsmTHjBuXsIokHHvisu6N2rzKnH1BjF0dXHd9gbpYF1ZcvaLb3xz38iR7me1f2sAumn3y6p1108WfTnv5ci3n+1t7md3f0tmP436\/0Mf+8t699khb4np\/xGsdwLOdwLm3QFm3SNn3QF33SN2NgHoyJsTHG3Xcs2jEzdubQVJeyc2JuzJG5MmfmzrnEgpgQG8bgi10o8EhkldjIW\/hDcc+Y4eaG4YPMJQP7mVP79DKH9GgyezTW20XQqFLlv+5H5KGG6nTKdM9mzYBC3r7GPW\/T5Dh2xubIwomdRhZRC9pgYbVTY\/2qWY31q2c2QN3q6fV1q6fV17ZOqa9bMalbw1sTGuvfGtdYt3xMXe2K0bU1y0fW1qwYJoszvvJvfs7rHMfxnMf5tEN7tEv79EN\/rm9gPIyL8THOidVVdtyMn3kwH+bl7tvjNebN\/IkD8SAuxIc4+eIXCnxizeIr\/nGDXa\/Zn5lqL4+y+GKRxD1xXAYdfsggM3i\/fqb\/br3tbhkLqm5j60390Bp7jxyLr+o+JVNqqbSLLnbW8g05+\/BEtipj0uy45VMmmU6aRKLCwvf8jNc4hmM5h3Npg7Zok7bpg77ok74ZA2NhTIxt9IeG2rEyZsbOQpK5lMulcWeUgPIW\/y1Fqyxgnrovb+69JmcuPyNjjjkwbeZPk+LZW36jy1eY2qqE3b2aMyVlluyetovFK8\/KmC9dkTU\/uDXaVXzrya572Zm5MUfmypyZ+xlHZMySPdI2JsSGGBErYkbsiCGxJKbElhj72t5S4JHIKsHkLf5xg0ujL9zW214efUQWXyySuCeOy6CXfajenLe01py0T405bEGVXVDNn1Aw00bm7T1y4wdLweqfNcP7ZO2ii4ddWrpFD7w0VqfsjltlXn4hzyRMkvdIge\/5Ga9xDMdyDufSBm3RJm3TB33RJ30zhpP2qbZjYmzXndxox8qYGTv38zGXcrk0jkciq8RG3sIfN745bqT5yujh5tYRQ8z1wwaZTw7ub3fDzu7XYk7s3dN8sGezOai5m1nUrcHeIze1ptreGzeyVDRDKwtmULFg+ssCjAVXr1zWNMtCrDGTMXXptF2IFVPi2WTSpGVhRkz4yr\/5Oa9zHMdzHufTDu3RLu3TD\/3RL\/0zDsbDuBgf42S8jJvxMw\/mw7x8840bxMSaxVf8FcXhjBJQ3uIfimVPFMzz38ybR27J2cuXPJzCbtdBu6XMzpNTZmj\/pKkuRQuh5oaEGdIvYSaOihaOe81NmUMXpe2lz48ck7GLIx5mueuTOfPgDTl7f9xjd+bNk1\/J2wXTs1\/P20UXfzbtL48UzD9+WDCvPlawY1j5i6JZ+3T0JC3wPT\/jNY7hWM7hXNqgLdqkbfqgL\/qkb8bAPBgTY2OMPJzBmBk7c+jeGM2JuTFH5sqcmTvnEgtiQmwYgy92ocAjkVWCyVv8FcWBRyKrxEbewq8o7cEn1iy+4q8oDmeUgPIW\/7jBpdGXflywl0d\/\/tVo4cg9cVwGvfa8rLnk5Iw564MZc\/SB0SJyt1kpM2ti0kwblzSTZPE1bljSjBqctIsudtb69IgeeOlWn7A7bqVihcllK0wyGcH3\/IzXOIZjOYdzaYO2aJO26YO+6JO+GQNjYUyM7dZLs3asjJmxcz8fcymXS+N4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPrFm8RV\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEht5C7+itAefWLP4ir+iOJxRAspb\/BXFgUciqwSTt\/grigOPRFaJjbyFX1Hag0+sWXzFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RG3sKvKO3BJ9YsvuKvKA5nlIDyFn9FceCRyCrB5C3+iuLAI5FVYiNv4VeU9uATaxZf8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxkbfwK0p78Ik1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPrFm8RV\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEht5C7+itAefWLP4ir+iOJxRAspb\/BXFgUciqwSTt\/grigOPRFaJjbyFX1Hag0+sWXzFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RG3sKvKO3BJ9YsvuKvKA5nlIDyFn9FceCRyCrB5C3+iuLAI5FVYiNv4VeU9uATaxZf8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxkbfwK0p78Ik1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPrFm8RV\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEht5C7+itAefWLP4ir+iOJxRAspb\/BXFgUciqwSTt\/grigOPRFaJjbyFX1Hag0+sWXzFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RG3sKvKO3BJ9YsvuKvKA5nlIDyFn9FceCRyCrB5C3+iuLAI5FVYiNv4VeU9uATaxZf8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxkbfwK0p78Ik1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPrFm8RV\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEht5C7+itAefWLP4ir+iOJxRAspb\/BXFgUciqwSTt\/grigOPRFaJjbyFX1Hag0+sWXzFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RG3sKvKO3BJ9YsvuKvKA5nlIDyFn9FceCRyCrB5C3+iuLAI5FVYiNv4VeU9uATaxZf8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxkbfwK0p78Ik1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPrFm8RV\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEht5C7+itAefWLP4ir+iOJxRAspb\/BXFgUciqwSTt\/grigOPRFaJjbyFX1Hag0+sWXzFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RG3sKvKO3BJ9YsvuKvKA5nlIDyFn9FceCRyCrB5C3+iuLAI5FVYiNv4VeU9uATaxZf8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxkbfwK0p78Ik1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPrFm8RV\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEht5C7+itAefWLP4ir+iOJxRAspb\/BXFgUciqwSTt\/grigOPRFaJjbyFX1Hag0+sWXzFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RG3sKvKO3BJ9YsvuKvKA5nlIDyFn9FceCRyCrB5C3+iuLAI5FVYiNv4VeU9uATaxZf8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxkbfwK0p78Ik1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPrFm8RV\/RXE4owSUt\/grigOPRFYJJm\/xVxQHHomsEht5C7+itAefWLP4ir+iOJxRAspb\/BXFgUciqwSTt\/grigOPRFaJjbyFX1Hag0+sWXzFX1EczigB5S3+iuLAI5FVgslb\/BXFgUciq8RG3sKvKO3BJ9YsvuKvKA5nlIDyFn9FceCRyCrB5C3+iuLAI5FVYiNv4VeU9uATaxZf8VcUhzNKQHmLv6I48EhklWDyFn9FceCRyCqxkbfwK0p78Ik1i6\/4K4rDGSWgvMVfURx4JLJKMHmLv6I48EhkldjIW\/gVpT34xJrFV\/wVxeGMElDe4q8oDjwSWSWYvMVfURx4JLJKbOQt\/IrSHnxizeIr\/oricEYJKG\/xVxQHHomsEkze4q8oDjwSWSU28hZ+RWkPPqlIZZPLZl052bsAUBS8kcqm3ozeV4LJW\/wVxYFHIquEUSGXWPaLm1q8CwBFwRvikdDvk++rfDL51hdGDPEWf0UB\/CE+WV6RyCbu6r1z99W+RYCitMzusTZdSH2l7b0llLzFX1EceCSyShgV5H3y0F1Kq32LAEU5fEHV2lIhEfp98n1VSKXu3q2hbq1vAaAosFtj\/bqqZPIe\/JJKF9PP992l1zrfQkDZfum7oNf6dGX6BTyCUUKpkKtY9sfvFLwLAEXBG8VCRejdl1RNZfL5Y\/asWudbCCjbL8fuWb2+rioZ\/H2yE0pVp1LP79WtYb1vEaBs34gvNtakUu\/ybbUsBu+r7FVcNf7kkd5FgbL9gAdK4oVMVebreCOySDhlsxV3HrV\/eqVvEaAoHzogvVoWgl9us0tIVddWJu4b2juz6vYPN3kXBcr2Ax4Y1iezqrE6uU3eJzupqtp0+r6WXG7Vef17excEyvYFPuidy62uT6fxbVVkk3bKFJOHZmsyf6zsWXxj9NHDzIJbZ3kXCkrXg1yTc1kALsvWZl7M1eeOaLPFtlCqqljx7IlL062+hYCy\/XLyIem1NVUVz+GRyCrhVVuVPLSpNvXHoX0yb1x\/SqN5+Wt9vQsFpetBrsn5sL6ZZc11qReb65Pb8n2y06pKJg+pS6d\/35LLLjutTy\/zjbEjvIsEpWtCvsm7LADfkgXgH+ozmcParPHvlcwkF+fqcj9LppPreuzYtGzCGaPNgtv9CwilfCGn5LbH1KY3yXW+IfdkMp9c0maDba3q6sqKe4b2S7x137U576JA2X7AA8P6J5bXVVfchzcii2xb5eV9smdj6mfZdGLdfrOKy+7+aLN57ev+BYRSvpBTcrv\/rMo3yXWvbqknqytj8z75HymbSu3XlM08lkokNsysrV720QF9zDfHjfQuHpTyhryS35k11W+R7+Zs5qeVyeSBbVb4j9SSq8n8j\/B8IpVY3ziq7s2RRwwxMy6b6F1YKPGH3JFDyeVb5DRXm3leFv0fI9dRymOnxbVVFb8ZPST51m0fz5p1z\/oXCkrXg1yTc3KPB\/BCZInYqaW5LvU\/TbWp5zPpxPrZ4\/NvXn18g3n8M728Cwsl\/pA7cjh7XP4tcir5fb5XQyrO75P\/qZobs+kLGtLpZ5IVFRtHl4pvHtfSw1w\/bJB3UaGUB+SPPI4pFd8ir5LjZ5uy2QvJd5T2\/16NwgdkUfhAuph+LVNMt3Yb37Bm2JKBZvJ5Y828m2Z4Fx7KtoOckBtyRK4ylek15I4ckkuhG4ktE+3foynxeDZTse6g3VKvP3Rjzmx8zr+AUMoXckpuD94jtYxc92pO\/JTcRxYoC9n3yaa65AM1lcnXhNZdJxfXfOzIevPApd3NX77cx7vwULYd5ITckCNyVVtKriF35JBctuW0K6tGWFybTt9TlUq9lE8m396hqrT6gz2bzaWD+pmvjB7uXXQo2xbyQn7I08Sq0lryRv4aMumvkc+2vG519RMOyZbSt2eqMy+wu5Svz63sPrnb2iH79zfjTxlpZl4+ybtAUbY8xJqYE3tyUGjIrSInkpvfZmuyd5CrtpyVu1qaGxL\/070x8VwmXbF+3tTU6zdemH3nuQfy3oWFEn\/I3U0XZc28aak3yGmPbonnW5oTXWX3xb5PNlanbm+sSb6Qlv+TLY3plXtPL649\/5A6c8e5TeaJ63XnMBRPfraXjTmxJwe9u6VXZSQn3WqSv22qS3Wl98n\/Rj2FA6pTqZvr0+lnM4nE2rpMetXk6qrWpd2bzIf79TafHTZILykHgjgT73Ml7sR\/SnXVGsnH6qzkhfyQJ\/LVlrdYaIxwWKaY+rQsPh5PF9OvJpKJjcXm\/MrGMfWt\/XZtMSMOG2wmnjnazLxispn\/+ZneRY3yXogVMSN2Iw4dbPotbDHElNgSY2JNzIk9OWjLRVdXYzJZcWivpsQ3ayoTr9aUEqt3mZZ6\/ZNnZdf98Pa8Wf5z\/QiauEFOyM2VZ2U3LJieeoOc1VQlXm1pSjyYy1QcTk6j1HZp2ffJmmLi0821ycdrKpOvppIVG\/v3SK+cN6HQesLe1eaKYxrMVy9sNj+\/oZf5+1f1YZTOQqyIGbEjhsfvVW2IKbElxsTaxlxiTw7acqHqWMOEgwuJxBWyCPl+VSr1T\/m3acxkVo0tVa7eo7F+49G9eth70m6QRcu9Y3QX8T+BeBE34kccF3VrMBLXVuJLnIk3cSf+5KEtH2WlgjBe2C+ZTn44W5X9crY6+8t0QRaJ8ptYKpt8m53EmgFVK5onNa5msTjs4IFm7HHDzeRzx9qdrnk3TvcujroCzI05MlfmzNyJQY8dmzbUDq5uLTTkVxMjYkXMiJ0s+O4mlsS0LbbEWNW2+1JZqLi5vibxXDpVsa6le2L5PvNSyy89NWO+9umceeFB3TkMxW8fytuYE3tyQC7ICbkhR+SqLWeqdu+T6XTFhxtqUl9uqkv+srqYfJVdxEIu8TY7iRMGZ1csmlZczWLx4iPqzU1ndDPf+Fh3u6v45y582Zm5MUfmypyZOzHYd2blhsnDcq19uqVXEyNiRcyIXVNt6m5iSUzbYqvvk1tWSWGksKdwSm06dWt9JvW4LFr+kUkk3s4lk283ZzMrR1UWV86pq317Sfcmc3xLT\/vxJVcM7m9uHj64y192Zn7Mk\/kyb+ZPHObW164bWVlc1ZTNrCJOxIu4NWQyPyOOxLMtrsSXOHd51QkjhLkCheGsdGX6pkxV5tuy6HlGFj8vyaJnbdtCqDVXl11Z2bO4goVj45i61d2ndmvtO7+XGbiojxm6eIB9EIIF1YTTR9n746ZcMM5MvWgHM+2SCWb6pRPtoos\/m7bT1VPM7GunmjnXTzNzb5hu5t88w+xyy0z7JC3wPT\/jNY7hWM7hXNqgLdqkbfqgL\/qkb8Yw9KABdkyMjTEyVsbM2JlDuphuZU7MTeb7Uq4m+1y+Pv\/9bG32Fpn7RW2xICbEhhipNk929yWXqbhKFiA\/rKqseMnuvrQkls+fnlp+6gcy666\/IGu+dXPO\/O7hgln91HsXNIofYkXMiN1152fNKYek1xFTYkuMiTUxJ\/bkoC0Xqs3Te94na6sSNzXWJL8tPFNTmXwpm0ms5cGGqmKytUd9auXglswKFo5zdyis3ndWZeuH9qg2px9QYy48rM5cdXyDuVkWVF++oNneH\/fwJ3qY713Zwzz6qZ7mJ5\/uaRdd\/Nm0pz\/XYp6\/tbf53R29zYtf6mP+9yt9zD\/v7WufpAW+52e8xjEcyzmcSxu0RZu0TR\/0RZ\/0zRguOrzOjomxMcZ5MlbGzNiZgyzqWpkTc6spJV\/qXp96rmdj+vvd61K3NNQk9H0y3iIfo4SFwpGFROLSmlTqjvpM+tGadOrXpVTqn9lkopWHGvLJ5NqadHplz1x25cBC\/q1xVZWt02qqVu3aWL\/xgOZGc1iPZvsQxJl9W+yu2ScG9TeflMXVp4YMMJ8eOtA+JHGTLLg+P2KIuXXkEPPFUUPNXaOH2YXYfWNG2I9PcZey+cq\/+TmvcxzHcx7n0w7t0S7t0w\/90S\/9Mw7Gw7gYH+McX1W5Wsb9JuOvTadXMR\/mxfyYJ\/O185b5Ewfi0RYX4qO+\/Q9UFLoLQ4VJAv\/59xW4nHSyLKg+KgvHm7Ol9F12QVWdfSJXm3shW5v5Q7Y686dMKfPXTCn9dxaW6XzqFfn6lnxdmcqlViczyTXJdOLtRDKxoSJR8Q7wPT\/jNY7h2LZzOPcl2qJN2qaPXG3mN\/Rp+5YxMBbGxNjaxshYGTNjZw7MhTmpwutfuy\/CWaXKitsaahNPVhUrXmbHqpCrWMvu1cSRyWX77ZJadeqhmfVXnpUxX7oia35wa7Sr+NaTXfeyM3NjjsyVOTP3M47ImP0XpFqnjEmu6N0jsaKQr1ibTlesI2YSuydqShW3E8u2mOruy7bT+75PSs4+2lyburm+KnUXC6putcknZHH1QnNd6g+Ntck\/NVQl\/1pbSv6dhWVVIfmKLMTeKhWSK4u5xOpcNrEmK++JssjfkOA9UuB7fsZrHMOxnMO5tEFbtEnb9CH8hj7pmzEwFsbE2NrGqO+T258yAreEDBDGCbMEdsOWCscJ51SnUtfIYup2WWQ9WJ9JPVaXTj1Tn07\/Xr6+KD\/\/S1Uq9b+y4PpHMZV8WXhDWC6LsVXZpPwikUisTSUS61mYSVuGr\/ybn\/M6x3F823kv0w7t0S7tt\/XzDP3KYu4hxsF4GFfb+Bgn42XcjJ95MB\/mpVKpylTv2X2pLFZc31CTeKixLvF0bVXipVy2Yi0PNlSXEq09mxIrhg9IrGDhuHBmavXiXVMrjz8ove4jx2TM5WdkzI0XZc1dn8yZB2\/I2fvjHrszb578St48dV\/ePPv1vF108WfT\/vJIwfzjhwXz6mMFs+yJgln5i6JZ+3T0JC3wPT\/jNY7hWM7hXNqgLdqkbfqgL\/qkb8ZwxZkZw5gYG2PcVcbKmBk7c6ipSrQyJ+bGHJsbEs92b0x8p6mh4vPEoC0WxER3X1QqlUqlUm33crsvQwS3+7KPwGVQdjjOz2Uqrm6orbirplTxQPeGxBMNNRXP1FdXPFdTVfGCLLZelMXl31l0yYLylcpCxeuFfMWb+VzFClmMtWYzFW+nU\/+3+8L3\/IzXOIZjOYdzaaOtrRdpmz7oiz7pmzEU8xX8Fnt+29jYfWGsuvuiUqlU260qKv4\/C8C3x+g2GpEAAAAASUVORK5CYII=","width":483}
%---
%[text:image:94a8]
%   data: {"align":"middle","height":24,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAABgAAAAYCAYAAADgdz34AAAAjElEQVR42mP4\/\/8\/AwgnJiYapKamfgfS\/ynBUDMMYOYywBggiYcPH\/6nFIDMAJmFYQHIdmoBqFm4LZjrYPd\/gpoyGIPYVLeA5j6gmwUlJaVAxUlgDGKPBhFODaQG1QgIoqKtr\/6r99wlCYP0EG0BSMOWe\/9JwiA9oxaMWkBHC2ieD2iSk+lR6dOk2QIAjF+EgB\/BqfoAAAAASUVORK5CYII=","width":24}
%---
%[text:image:02c3]
%   data: {"align":"baseline","height":24,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAACgAAAAsCAYAAAAXb\/p7AAADlklEQVR42u1YS0hUYRQejR4UvR+SvaCyWiS2DIoCKWjVYzG2SsYWQ+a8HRwXFkOgqdGLSoSeqyBaJUGLCKGkNpGtgiyScnpYBpaU5au+E+eH03Wu93rvP2OEFw46955z\/u8\/7\/\/3eDQ+4XD4Eui65199AK4d1DEJcBLgfw0wGo2ujkQi1yoqKlY5AFgDqnWw5lpaMxaLrbBkDgaDm7HIEKjTCcjxPqFQqABrdYEGsHaRXaESCAyCXpNFMwwuReDw\/77xusurQGJna0ysPR2K94CnGdQKesnUyu92J5PJaelk4c51Chzcu9dp0O9nkO3yvd\/vnwqlEbzvAf2yoB5sIkwyBt0doJ+0Qbdu2AXyC8UrOVuNQH5Q3IJegfrTfH8ikwC\/A9hjsdaYCQQCG6D4vVj0DShB7+HKXMGaQ\/EFADEGrPhJdn1GAhoZvRDKX4jFTvt8vhlWchSD4D0OGiE5AH9eXl4+PxNF+IoCB8sccyBfreQB8qJWcAC0CYqHeYE2cqEDNTmQvcc6hlC+CnXWq\/PCtTtdeGGr0HNWFz7aeTcr\/eT1eqe41PVWJYxd62zkovwXqQ6Cv8vErm9r8MZNEctLVf9Ph4GwecSOjPSQu8V28e6chmRrFPq28btHJhhSBKDIBH0B726HEDilAWCtsGCx6MmjMNgaHqBkiygPl3UmHE1OrjOEiqoqsqDHGizYxrqGAXCOriL9jJUOoq3lO9UDQItpQGD3PtXZRapFHB51oSchwiWsDWA8Hl8Cpb2svA+WWO4AXJ7Q0Z1IJObq7sUBN\/UQLr0hrHfANSCaQihrobiBf+dC+QOxSNk4MrdEyN1VvRy6T+DdVbOp2wpcCyutN8yDahjtVZ3A4sS2ALwflYxhaK1n0C22QfL8dkuNRYZBlKxxRLj6gg3XNgj+w8beLOriHcv50gocJ8wsfP\/ASgfMDlRs8XzwfGPeThMr2QcpEqFprJmPSoSwSvMYfCcFX6nFlNPEfAGrUuC1GkhxQpspTnTfKysrFxl5qqqqZouy0mU81ZmApB6cp2vKlrFVk+Z7TGRuPOsXRZSNfGYmEO\/ofoXmOiKKS3Ga6wPYeRNxk9Vo49BONAIL1mUdIBa9bxPgn+zMOkAqIXDdQbp1sKAy6uWeyWd0Cyuk5LDh3pTtez\/NSVJqNwbh5kNZB8htkTrP1zHA9dM1nZ07nExmc50ZQGA7M+GxyLden9MA\/OLm\/KKe34xPoKAD7jPkAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:0c22]
%   data: {"align":"baseline","height":23,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADoAAAA6CAYAAADhu0ooAAAEp0lEQVR42t2a208TQRTG67OJxvv9fiGoD6LGgPiCGo1G\/wljTKDl1pL00RuKIKCIIiKg6ItB8IJ38K4Panz13RcfSBBBQQHRek4ys\/kYpu1uu2132+Sku6eb6X7zmzlz5ux6PEn6lJaWbi0uLu4mGyLrJWvMz8+f4UmnjxA5QhZS7HNZWdnUdNE5hQR9EsLGioqKWuj7kRRbUlJSmS40D4Co4yD+rfAPEdW5rhdKQj4KQQM4J0n0DhjCVW4XuR9oHlV\/J98rSZVsnmuF0nz8oNIsLCxcFQwGp4vf86AjzrhV5D4dTTq+Tr8d0VD95fP5Frpx2L4XAgYlTQpMq+n8DxKm4+0wV6tdJZIo7YWbPwbi26QfqdL5S+H\/7SqqdMPvJE2iOFPOTUEzpM5bpEodUOMWkXs06yb7r6qZEc5dOn\/hKqqQCESiOYkqic4Ff62jRZKg3XCzJ0B8q0akjupzSZU6aZGTl5Q34kZ\/BgKB2ezzer3LOMcNJ5SpSvJIlY7POTWn3QUBpRzEt0QQqYvMzxxNlW7staRJQ3gO0Bw1IdSYz9Qx28Bf57QhuxNu7iSIbzYhclKEpvZ6HElVR5OOl5qkGZEqdcB5p9DMC0OzyYJIXaTuFr4R6rzFTkj3jK1WHDRDarSmdnPAX59qkbkQaU+B\/7IqglM7+g4qVqu5rhzaeeoIqpC2RaVJN52pGfYbdFRlW0iVrr2QcppkFSC+MUxUNSt0AlU6f5JSqpCuGcUtv9+\/JExZ05JQpErf2eC\/mOxIi4v6aRDfEGGdtCJUjeCPhW+Uk5BkCu2xQjNGoQZVWl+30Pk\/4W9I1tzM0RWfeVhFyXysCp0QyaHoPUZtLU\/G3OxWadIfL+Dilt1CMZrTtZuB6qVE7zezdUVnDv0mctlYhKpUHyaFKoR6SzTjEYr\/pVBtTDhNLDZz0m1ydxKrUHWdfiCp+ny+FYmgKUP8sHx8YJamDUK1VDnVtHs5wSFTDeLrLOw34xGqrtf3E0IVgoBRiiwoKJhvlqZNQjEubIKOb7Jr3TQaxeIyF6+sbMFsEKqu2\/ZShQZVmsPJFhqOKrVzxTaaWFTW7SNNCD3IlUI08h2KYXOO63eXpErtrYwnCHWpNDniWqVpsxlUacnLAhDNsa6bWTqaolIQSrFVwei6FxdVGlZ3baY5SNav2KCdVLlYblXkRqB5FnqvOlYKNgWjUJjsTEIZpzbXWIm0d9QCMlfneI\/oFKFKhoZgWs0GIP7zv+qDHu7BeOZVAoSqWZqEM+73+9eaodlpN80ECjXiBwLih87Rnoith4vrgGZlvJEyQUJVqrdNUaULOmRp0U6a8uUMssNo\/BDYBqHDnKlppt21qDTxwQ7vGhywbkbrxBrN1Bsny9DRbFcLxV6vdxad\/3C6UJyryvRrU7OgdfBjPYivcIHIkCYX79BSpZObLqYZkSq\/kicjaqZ04oMcrpS7SGRIzeJIy60JVDk6SZpcbRdDeRr5v2hyU6fbV\/l8VVlXm5lcX0wJsTveYpMVw14PzMOGNBQqE4h+3M8x5hti3UwH64S52y6D0YALA49Z6+P3hCXiDLH2fEsjgd+ZKr9wyRr\/A+UKAPezYlA8AAAAAElFTkSuQmCC","width":23}
%---
%[text:image:75ef]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:9fd7]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:536d]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:9419]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:7dc1]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:button:9847]
%   data: {"label":"Load Datasheet","run":"Section"}
%---
%[text:image:8de7]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:dropdown:9878]
%   data: {"defaultValue":"1","itemLabels":["10","1","0.1","0.01","0.001"],"items":["10","1","0.1","0.01","0.001"],"label":"Ts","run":"Section"}
%---
%[control:button:116b]
%   data: {"label":"Define Sample Time","run":"Section"}
%---
%[text:image:95c0]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:slider:6273]
%   data: {"defaultValue":3600,"label":"FinalTime","max":7200,"min":1,"run":"Section","runOn":"ValueChanging","step":100}
%---
%[control:dropdown:6540]
%   data: {"defaultValue":"\"Continuous Discharge\"","itemLabels":["Continuous Discharge","Periodic Discharge","Pulsed Discharge"],"items":["\"Continuous Discharge\"","\"Periodic Discharge\"","\"Pulsed Discharge\""],"label":"Type","run":"Section"}
%---
%[control:spinner:3cc9]
%   data: {"defaultValue":10,"label":"MaxCurrent","max":20,"min":1,"run":"Section","runOn":"ValueChanging","step":0.5}
%---
%[control:spinner:13ea]
%   data: {"defaultValue":10,"label":"MaxCurrent","max":20,"min":1,"run":"Section","runOn":"ValueChanging","step":0.5}
%---
%[control:checkbox:6f2b]
%   data: {"defaultValue":false,"label":"AddNoise","run":"Section"}
%---
%[control:button:5344]
%   data: {"label":"Define Discharge Scenario","run":"Section"}
%---
%[text:image:320f]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[control:slider:6ac3]
%   data: {"defaultValue":0.5,"label":"SoC0","max":1,"min":0,"run":"Section","runOn":"ValueChanging","step":0.05}
%---
%[text:image:409f]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[control:button:5cf4]
%   data: {"label":"Check Answer","run":"Section"}
%---
%[text:image:77e9]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:93b0]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:8d35]
%   data: {"align":"bottom","height":24,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAACgAAAAsCAYAAAAXb\/p7AAADlklEQVR42u1YS0hUYRQejR4UvR+SvaCyWiS2DIoCKWjVYzG2SsYWQ+a8HRwXFkOgqdGLSoSeqyBaJUGLCKGkNpGtgiyScnpYBpaU5au+E+eH03Wu93rvP2OEFw46955z\/u8\/7\/\/3eDQ+4XD4Eui65199AK4d1DEJcBLgfw0wGo2ujkQi1yoqKlY5AFgDqnWw5lpaMxaLrbBkDgaDm7HIEKjTCcjxPqFQqABrdYEGsHaRXaESCAyCXpNFMwwuReDw\/77xusurQGJna0ysPR2K94CnGdQKesnUyu92J5PJaelk4c51Chzcu9dp0O9nkO3yvd\/vnwqlEbzvAf2yoB5sIkwyBt0doJ+0Qbdu2AXyC8UrOVuNQH5Q3IJegfrTfH8ikwC\/A9hjsdaYCQQCG6D4vVj0DShB7+HKXMGaQ\/EFADEGrPhJdn1GAhoZvRDKX4jFTvt8vhlWchSD4D0OGiE5AH9eXl4+PxNF+IoCB8sccyBfreQB8qJWcAC0CYqHeYE2cqEDNTmQvcc6hlC+CnXWq\/PCtTtdeGGr0HNWFz7aeTcr\/eT1eqe41PVWJYxd62zkovwXqQ6Cv8vErm9r8MZNEctLVf9Ph4GwecSOjPSQu8V28e6chmRrFPq28btHJhhSBKDIBH0B726HEDilAWCtsGCx6MmjMNgaHqBkiygPl3UmHE1OrjOEiqoqsqDHGizYxrqGAXCOriL9jJUOoq3lO9UDQItpQGD3PtXZRapFHB51oSchwiWsDWA8Hl8Cpb2svA+WWO4AXJ7Q0Z1IJObq7sUBN\/UQLr0hrHfANSCaQihrobiBf+dC+QOxSNk4MrdEyN1VvRy6T+DdVbOp2wpcCyutN8yDahjtVZ3A4sS2ALwflYxhaK1n0C22QfL8dkuNRYZBlKxxRLj6gg3XNgj+w8beLOriHcv50gocJ8wsfP\/ASgfMDlRs8XzwfGPeThMr2QcpEqFprJmPSoSwSvMYfCcFX6nFlNPEfAGrUuC1GkhxQpspTnTfKysrFxl5qqqqZouy0mU81ZmApB6cp2vKlrFVk+Z7TGRuPOsXRZSNfGYmEO\/ofoXmOiKKS3Ga6wPYeRNxk9Vo49BONAIL1mUdIBa9bxPgn+zMOkAqIXDdQbp1sKAy6uWeyWd0Cyuk5LDh3pTtez\/NSVJqNwbh5kNZB8htkTrP1zHA9dM1nZ07nExmc50ZQGA7M+GxyLden9MA\/OLm\/KKe34xPoKAD7jPkAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:0e9f]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[control:checkbox:13a4]
%   data: {"defaultValue":false,"label":"Temperature","run":"Nothing"}
%---
%[control:checkbox:9dd0]
%   data: {"defaultValue":false,"label":"Voltage","run":"Nothing"}
%---
%[control:checkbox:82ad]
%   data: {"defaultValue":false,"label":"Capacity","run":"Nothing"}
%---
%[control:checkbox:4111]
%   data: {"defaultValue":false,"label":"StateOfCharge","run":"Nothing"}
%---
%[control:checkbox:0ffd]
%   data: {"defaultValue":false,"label":"Current","run":"Nothing"}
%---
%[control:checkbox:7a3b]
%   data: {"defaultValue":false,"label":"CycleLife","run":"Nothing"}
%---
%[control:button:2673]
%   data: {"label":"Check answer","run":"Section"}
%---
%[text:image:33d1]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:editfield:292c]
%   data: {"defaultValue":" ","label":"SoC0","run":"Section","valueType":"MATLAB code"}
%---
%[control:editfield:0c81]
%   data: {"defaultValue":" ","label":"Vpol0","run":"Section","valueType":"MATLAB code"}
%---
%[text:image:1bcd]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:6b0a]
%   data: {"align":"baseline","height":20,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAADUAAAAxCAYAAAB6d+FmAAAC0ElEQVR42u2aO4gTURSGs6Lugo1WW2ghgiyCr1VWbRSR9YEgKoKohcQmEDAviYhBIaVbbKEWYi22YidoobUItoqwjSui6wt119Wsj+\/onXAcJslMZpI7AxP4Sbh37pnz3TP3zJ2TyWQS9imVStvRK1G5XL5ZqVRWZpL8MUCf0G+lz+hYIoGIyDYPIEc\/i8ViLmkRGkMfWwA5WkD7EwHEutmCs+87ADl6zfHLm4MLhcIqGs7RcV0WoA1xCa3vIkL\/CTsX\/w7G2Bka5oIMjlo4M6GBmOTRABHSeirh3S0LzSYQugHHgAPEJG+l7UOXtr6LgQeqYQZdRVf6Jc5frdfriyKIkOgHQToi1+0XpxGD+ywnhc348a5bICboqLMYmx02784hgRYAOqEzjHWoSIHiABU5kG2osECMP9lqC2IFiqS0qSdAtqAM0Ey3QOhUp81iX6F6DtRvKM6xsedA\/YQKCdQgyx0PcrKeQ4WNkE4K+LhGb6usQOHQOnnOCb31+WdrNW1TQC22BoW9Ddh9i6bRfNDdNkCH1c59LW0vpc8qFDYfo\/tkvMFqtbqM3xdkffgAmseXQ44dM3ba6bcGlc1mh9yzbaK3k\/Y37YAYc9Dl47A+xhoU0dlh7A579I3qRx6lbwAd8PAxHlA4V5BF3ea8Z11Ac62e52IDhb1bZuZL+lFdRWtQpflZzj3exlZsIvVc2b7jdW8xiWSWVL2ng4\/2ofL5\/Ars\/XJdXudN9wC\/R4Ce5PurFH58RN0+FLb2et130D1VVJlCu3zasw9FFC67dwboialUnZadQcBJsg+F09ewd9tkwLFcLrckZOTjkSgi3pmkUClUCpVCpVApVAqVQqVQ0UDp6s5IHKFMeaz5doufYuYz9bf\/XXmXQaqgcZH4I34pqBd+Qluz\/LpBUF3qCEUol3LgwyQAEbFHUrDxW6OTyk7NFEsaMYNpGL9qfoH+AOOEPfJuI6OmAAAAAElFTkSuQmCC","width":22}
%---
%[text:image:7d97]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[text:image:58b0]
%   data: {"align":"baseline","height":26,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAApCAYAAAAiT5m3AAADOElEQVR42r1XSWgUQRSNGndR3Ii7V\/EmCCp4DaIe1Oh4EMHBwMjsq47Eg+OOJ0VIICAeFAIeXEADHgyoqChE1ASNhISAxH0jg5gxq+\/FX1A009PTM93T8OiuX7\/q1f+\/+tevqqoCTyKRWBmNRo8Cj4GPwF++I5HII7zT8Xh8eZWTTzgcnh6Lxc5j8kFgHMgCT4G7wBPgl8j\/YBGnfT7f1LJJg8HgQrGQE3diAXVciK5DIsi3o7+devh+4Pf755dMmslkpmGih0LaiHa1hf5k6J0T\/TYrfdMHKz8pFjTr1kFWD9ltvJ8Bt\/Dt1d0rYeG4Y7ZJMbAG+A300HLKuHkw2SuxKAe8lQ3Gdjv6llLP4\/FMQfs1MMBQ2SUOyaoPihur0X4BDGEDHVGLYbwhawCG6QG6W6yu43jo+uwSt3IyWLlA2vt09+F7CwlDodAaaZ+Q\/j3inZn0GENil\/gd0Ke1rwEjgUBgDqzYIe4lBiBbkkqlZov7r2hjXtLldom\/0LVa+x7QK9+NGjHduUvkfcAdbUwb0G+XuNtg8WV6QeLXbCDeKzo9QJM2phPosEt8ExijG9nG5NuKJK6VTTeXrofudbvEh2TS49r\/eakQMeQXNV2v9Nfbzc9c8U\/GWv2LKkmYEat+r9c7Q+L9nZvOdhLBhOF86c+MWJ5JkLVIX6jUdM1Jbsgk3NU1RRBPHCzQ2crxZR0U3CBC8saKGO3NCNNGx85kpk4QPLfaXJr8jGPkKs4FfqesJv9kcP1OvFeXa70Z8Ygmz1KWTCYX4fuDqlAQhnUVIWafQfesXjjgF5zlCrGWSBQuyOm1nuEARqGTqRgxKxejrm1iYL+URKPFEktJrGSDpRJ3aYlGYRhFwjK8T+lyle+1yrUsYjMM5ZG9l0tBzk3iYvGfWE6XVWYniyvEci1RgjEpZwP6Itwi7jfppHy31Mz3HSeGNZvw8aOAUs5h0olUqqqPFVIhjlcI34wXsMMuWWhEb76ibwPw1U1ibmCzwm+tdil3HEyfhcrdBhetbrW6pHe5RNxiVeTXukTcVEyevupCjA9YEqfT6XlyGXOKuINnQ1GnEy9y6uJeBuFn3qXxxyzmnP8Amz0wy7TM4YgAAAAASUVORK5CYII=","width":19}
%---
%[control:button:39fc]
%   data: {"label":"Run Simulation","run":"Section"}
%---
%[control:checkbox:75ef]
%   data: {"defaultValue":false,"label":"Check box","run":"Section"}
%---
%[text:image:22c0]
%   data: {"align":"middle","height":35,"src":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAJYAAACWCAYAAAA8AXHiAAAA4WlDQ1BzUkdCAAAYlWNgYDzNAARMDgwMuXklRUHuTgoRkVEKDEggMbm4gAE3YGRg+HYNRDIwXNYNLGHlx6MWG+AsAloIpD8AsUg6mM3IAmInQdgSIHZ5SUEJkK0DYicXFIHYQBcz8BSFBDkD2T5AtkI6EjsJiZ2SWpwMZOcA2fEIv+XPZ2Cw+MLAwDwRIZY0jYFhezsDg8QdhJjKQgYG\/lYGhm2XEWKf\/cH+ZRQ7VJJaUQIS8dN3ZChILEoESzODAjQtjYHh03IGBt5IBgbhCwwMXNEQd4ABazEwoEkMJ0IAAHLYNoSjH0ezAAAACXBIWXMAABYlAAAWJQFJUiTwAAAJ+ElEQVR4nO3deXSNdx7H8c9zE9kFFbuoFImglo4tQuyTWBJkRk5NOSeIqN3Y6VCxtCmaIAmZqEHEViYIpiL2Cj3jYIxax9oQas8qy8298w8dTMjNs+S5z72f11+OPPk935PzPn5JPPd3ASIiIiIiIiIiIiIrJbz6Q3h4uFtxcXFPQRA8ADioOBNpTwGAm3q9\/lBiYuIT4GVYoaGhgYIgrANQXc3pSPMeGY3GkevXr98jhIaGNhUE4TwAO7WnIotQZGNj01onCEIkGBXJx85gMHylA+Cj9iRkWQwGQwcdgJpqD0KWRRCEOjq1hyDLxLBIEQyLFGFrykW1a9dGlSpVZLlhfn6+Sdc5OTnJcj9LV9Ffz6ysLDx48KDM60wKq1+\/fvD19ZU8FADMmDETjx8\/fu81QUFBGDhwgCz3s3S7du1GSkrKe69xc3NDRESELPdLT0\/H2rVry7yOWyEpgmGRIhgWKYJhkSIYFimCYZEiGBYpgmGRIhgWKYJhkSIYFimCYZEiGBYpgmGRIhgWKYJhkSIYFinCpCdIzV1G9j0cv3MKd7Mz4e3miSCvALVHsnqaDyvhTCIm7Z+DAn3hb3\/n5vQBvuw6HePbh6k4mXXT9FZ49HY6Ru+d+kZUAPA4\/ykm\/DAbzVd1xsmM0ypNZ900HdaU1Lnv\/filR1fh+7e+GJo8Bg9yH1bQVARoOCyD0YDzv1406dpNF3bAM6YDok6tht6gV3gyAjQc1t3sTBiMBpOvzynKxdQD89BydVccvZ2u4GQEaDgsg9Eo6vMuP76G7hsG4tMdo5CZU\/YLL0kczYYl1baLu+AV2xFL0mO4PSrAasMCgNyiPMw8uAAtVnXB4Vs\/qj2ORbHqsF65+uQ6eiYGI2T7SG6PMmFYr9l+KQVNYtrj6xPLUVRSpPY4msaw3pJf\/AJzDi1GszhfpN44ovY4msWw3uHGs9sISApB8LZQZGTfU3sczbH4sD6u7ynp83de2YcG0a2x4NgymSayDpoNSxDKvgYAxvf6E9aOWASPGvUl3e\/Lo9\/AY8Un3B5NpNmwyqOluye2jlmGqQHD4WIv\/mS7288zEJAUgqAtQ3H7eYaME1oezYZl6i\/ejS8v1Ak6fNqhD5InrkT\/Vt0gwMR\/8kqx51oqvON8MP\/oEhTyp8dSaTYssao5ueLLgWPx3YiFaFKrgeh1CvSFiDi2FN6xPki5ul\/GCS2D1YX1Skt3TySNXooZfUegsoOz6HVuPf8FA7YOQ0BSCG48uy3fgBpntWEBgE4QMLhdAHZOXImgNt0lbY+pN46geZwv5h75+v8ePLRGVh3WK1UcK2Nu0BisC1uMpnU8RK9TWFKERcej0DTWBzuv7JNxQu1hWK9pXq8xEsMjMavfKLg6uohe505WBoK3haJnYrDVbo8M6y0CBPyhbW8kT1iBQb\/rBZ2pvzArxeFbP6JZnC9mH1qE\/OIXMk5p\/hjWO1RxrIw5\/cOxYVSkpO2xqKQIkSdWwCu2I7Zfev9B\/5aEYZWhaR0PJIZH4ovA0ajqVFn0OnezMxGyfSR6Jgbj6pPrMk5onhiWCQQIGPhJTyRPWIk\/tv295O3x41V+mJEWgdyiPBmnNC8MqxwqOzhjZr8wJI1eiub1Gotep9hQjKUnY+EV2xFbf94p44Tmg2GJ0KRWA6wLW4x5A8biA2dX0etk5jzAkL+Ho+v6IFx6dFXGCdXHsEQSICCwdTckT4hBSPsA6ATxX8rjd06hVXw3TEmdazHbI8OSyNneEdP7jMCmz5eglbuX6HX0Bj2if4pHk5j2OHP\/vIwTqoNhyaRxzQb4bsRCRAwaL+mnxwe5D+G3LhA\/P7ws43QVj2HJrG9LP+yaGIshHfvCRmcjao384heIPLFS5skqFsNSgLO9I6b4h2Lz50vQ5kNvUWtsurBD5qkqFsNS0Ec13DGh12fwcBP3WHResWnv92yONH\/wmrnKepGDmLRNSDl3BEaU\/5yJms5ucKrkqMBkFYNhKSD5TBriDm5BdkGu6DVGtPlM0vNhamNYMrqUeQORe9fg8v2bktbxdvPEnC6TZZpKHQxLBjkFeViZloRdZw9JWsfR1gELe8zGVJ+xMk2mHoYlgRFG7D57GLEHNyPrRY6ktQY3C8LygMWoW7m2TNOpi2GJdOX+LUTuW4OL96Q9AtOoWkMkBEahh0cXmSYzDwyrnHIK8rDq0BYkn0kTfaogADhVcsRf\/KZgqs9Y2NnYyTiheWBYJjLCiL3\/OoaYtCQ8y8+WtFawd38sD1gEd9d6Mk1nfhiWCf7z6y9YvCee2145MKz3yCt8gdWHt2D76QPlOqH5bY62DpjT5c+Y4TveIre90jCsd9h3\/hhWpiXhaV6WpHWCvAIQ2zfSore90jCst9x6dBeL9sTj3xnXJK3TsKo74vt\/C\/9G3WWaTFsY1kv5RQWIP7IV3\/8zFSWGEtHrONjaY1bnSZjVeRLsrWTbKw3DArD\/wgmsOLARj3OfSVrHv1F3xPf\/Fg2russ0mXZZdVh3nmRi8Z6\/4twdaU9rNqzqjhUBX\/F9El9jlWHlFxVgzbHt2PLTPyRte\/Y2dpjuOx5fdJkCB1t7GSfUPqsLK+3iSUSnJuJRzlNJ6\/Tw6IKEwCg0qtZQnsEsjNWEJde216BKfUT7L0Swd3+ZJrNMmg3L1Fe5F+qLEXtwMzak75J8z9mdJ2Ne12nc9kyg2bBM\/f\/fmd8vQ0GxtANoe3r4YVW\/JfCs3kjSOtZEs2GZSkpU9V3rIsp\/IQY3C5JxIutg8WGJUUlXCZM7jsb8bjM0\/YIGNTGst\/h96IOEwCh4VRd\/mgwxrN\/Ucq6B6IBFGNIiWO1RLILVh2Wrs8XEDqMQ0W0mXOzEn\/dOb7LqsDq5t8OawGg0qyH+lBgqnVWGVdulJpb2no+hLQerPYrF0mxYtiJPcpnUIRwLus+Cq734o4aobJoNq75r3XJd37F+W6wJjEKLmuJOf6Hy0fRpM+Pbh5V5TQ2n6kgcFIdTI39gVBVI02FF+y9Er4+6lvoxG8EG49qNxPWJpzGsZUgFT0aaDstWZ4u0YTuwtPd8OFf63zunDvDqg7OjDyO2byS\/l1KJZr\/Het20TuMwrdM4nM48B6\/qjRmTGbCIsF5pV7eN2iPQS5reCsl8MSxSBMMiRTAsUgTDIkUwLFIEwyJFMCxSBMMiRTAsUgTDIkUwLFIEwyJFMCxSBMMiRTAsUoQqD\/q5ubmpcVuLZY5fT2H48OHi32mI6B24FZIiGBYpgmGRIhgWKUIH4LzaQ5DFOaszGo0pak9BFme3zs7OLtJoNN5XexKyGBkuLi7f6BISEvIBdBIEIV3tiUjzjhqNRr+YmJjCN97fISwsrJZer\/cA4KDSYKRNBSUlJTc3btz4UO1BiIiIiIiIiIiIiIiIiIiIiIiIiIhILf8FP3W3ny+MJMsAAAAASUVORK5CYII=","width":35}
%---
