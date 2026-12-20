classdef ALGORITHM < handle & matlab.mixin.Heterogeneous
%ALGORITHM - The superclass of algorithms.
%
%   This is the superclass of algorithms. An object of ALGORITHM stores the
%   settings of the algorithm and the data generated in current execution.
%
% ALGORITHM properties:
%   parameter       <any>       parameters of the algorithm
%   save            <scalar>    number of populations saved in an execution
%   run             <scalar>    current execution number
%   metName         <string>  	Names of metrics to calculate
%   outputFcn       <function>	function called after each generation
%   pro             <class>     problem solved in current execution
%   result          <cell>      populations saved in current execution
%   metric          <struct>    metric values of current populations
%   starttime       <scalar>	Used for runtime recording
%
% ALGORITHM methods:
%   ALGORITHM       <protected> the constructor setting all the properties specified by user
%   Solve           <public>    use the algorithm to solve a problem
%   main            <public>	the main function of the algorithm
%   NotTerminated 	<protected>	the function called after each generation of the execution
%   ParameterSet	<protected>	obtain the parameters of the algorithm

%------------------------------- Copyright --------------------------------
% Copyright (c) 2024 BIMK Group. You are free to use the PlatEMO for
% research purposes. All publications which use this platform or any code
% in the platform should acknowledge the use of "PlatEMO" and reference "Ye
% Tian, Ran Cheng, Xingyi Zhang, and Yaochu Jin, PlatEMO: A MATLAB platform
% for evolutionary multi-objective optimization [educational forum], IEEE
% Computational Intelligence Magazine, 2017, 12(4): 73-87".
%--------------------------------------------------------------------------

    properties(SetAccess = protected)
        parameter = {};                 % Parameters of the algorithm
        save      = -10;            	% Number of populations saved in an execution
        run       = [];                	% Current execution number
        metName   = {};                 % Names of metrics to calculate
        outputFcn = @DefaultOutput;     % Function called after each generation
        pro;                            % Problem solved in current execution
        result;                         % Populations saved in current execution
        metric;                         % Metric values of current populations
        starttime;                      % Used for runtime recording
    end
    methods(Access = protected)
        function obj = ALGORITHM(varargin)
        %ALGORITHM - The constructor of ALGORITHM.
        %
        %   Alg = algName('Name',Value,'Name',Value,...) generates an
        %   object with the properties specified by the inputs. algName is
        %   a subclass of ALGORITHM, while ALGORITHM cannot be instantiated
        %   directly.
        %
        %   Example:
        %        Algorithm = MOEAD('parameter',4,'save',1)

            isStr = find(cellfun(@ischar,varargin(1:end-1))&~cellfun(@isempty,varargin(2:end)));
            for i = isStr(ismember(varargin(isStr),{'parameter','save','run','metName','outputFcn'}))
                obj.(varargin{i}) = varargin{i+1};
            end
        end
    end
    methods(Sealed)
        function Solve(obj,Problem)
        %Solve - Use the algorithm to solve a problem.
        %
        %   obj.Solve(Pro) uses the algorithm to solve a problem, where Pro
        %   is a PROBLEM object.
        %
        %   In terms of the default obj.outputFcn, the result will be
        %   displayed when obj.save = 0 and saved when obj.save > 0.
        %
        %   Example:
        %       Algorithm.Solve(Problem)
            
            try
                obj.result = {};
                obj.metric = struct('runtime',0);
                obj.pro    = Problem;
                obj.pro.FE = 0;
                addpath(fileparts(which(class(obj))));
                addpath(fileparts(which(class(obj.pro))));
                obj.starttime = tic;
                obj.main(obj.pro);
            catch err
                if ~strcmp(err.identifier,'PlatEMO:Termination')
                    rethrow(err);
                end
            end
        end
    end
    methods
        function main(obj,Problem)
        %main - The main function of the algorithm.
        %
        %   This function is expected to be implemented in each subclass of
        %   ALGORITHM, which is usually called by ALGORITHM.Solve.
        end
    end
    methods(Access = protected, Sealed)
        function nofinish = NotTerminated(obj,Population)
        %NotTerminated - The function called after each generation of the
        %execution.

        %   将种群 P 作为当前执行结果存储
        %   并返回一个布尔值，判断算法是否应终止，即是否超出了
        %   函数评估次数或运行时间限制。
        %   obj.NotTerminated(P) stores the population P as the result of   ，
        %   the current execution, and returns true if the algorithm should
        %   be terminated, i.e., the number of function evaluations or
        %   runtime exceeds.

        %   画图obj.outputFcn 会在这里被调用，但其运行时间不会计入当前执行的总时间中
        %   obj.outputFcn is called here, whose runtime will not be counted 
        %   in the runtime of current execution.
        %
        %   Example:
        %       while Algorithm.NotTerminated(Population)
        %           ... ...
        %       end
        
            obj.metric.runtime = obj.metric.runtime + toc(obj.starttime);   % 累加运行时间
            if obj.pro.maxRuntime < inf                                     % 如设定了时间限制，则动态调整最大评估次数
                obj.pro.maxFE = obj.pro.FE*obj.pro.maxRuntime/obj.metric.runtime;
            end

            num   = max(1,abs(obj.save));                                   
            index = max(1,min(min(num,size(obj.result,1)+1),ceil(num*obj.pro.FE/obj.pro.maxFE)));% 存储结果的位置
            obj.result(index,:) = {obj.pro.FE,Population};                  % 存储结果
            
            drawnow('limitrate');                                           % 确保绘图任务（如果有）在图形界面上得到及时更新
            obj.outputFcn(obj,obj.pro);
            nofinish = obj.pro.FE < obj.pro.maxFE;                          % 是否结束
            % assert(nofinish,'PlatEMO:Termination','');                      % 结束时触发
            obj.starttime = tic;                                            % 重新启动计时器
        end
        function varargout = ParameterSet(obj,varargin)
        %ParameterSet - Obtain the parameters of the algorithm.
        %
        %   [p1, p2, ...] = obj.ParameterSet(v1, v2, ...) 设置参数 p1, p2, ...
        %   的值，其中每个参数如果在 obj.parameter 中指定了，则使用
        %   obj.parameter 中给定的值，否则使用 v1, v2, ... 中的值。
        %   [p1,p2,...] = obj.ParameterSet(v1,v2,...) sets the values of
        %   parameters p1, p2, ..., where each parameter is set to the
        %   value given in obj.parameter if obj.parameter is specified, and
        %   set to the value given in v1, v2, ... otherwise.
        %
        %   Example:
        %       [p1,p2,p3] = Algorithm.ParameterSet(1,2,3)

            varargout = varargin;
            specified = ~cellfun(@isempty,obj.parameter);                   % 检查 obj.parameter 中每个元素是否为空，返回一个布尔数组，true 表示该位置有指定值
            varargout(specified) = obj.parameter(specified);
        end
    end
    methods(Sealed)
        function Scores = CalMetric(obj,metName)
        % Calculate metric values                                           计算度量值
            if ~isfield(obj.metric,metName)                                 % obj.metric中不包含metName时，计算metName度量值
                % 对 obj.result 的每一行第2列的内容应用一个计算方法 (CalMetric)，并将计算结果存储到 obj.metric.(metName) 中
                obj.metric.(metName) = cellfun(@(S)obj.pro.CalMetric(metName,S),obj.result(:,2));
            end
            Scores = obj.metric.(metName);
        end
    end
end

function DefaultOutput(Algorithm,Problem)
% The default output function of ALGORITHM

    clc; fprintf('%s on %d-objective %d-variable %s (%6.2f%%), %.2fs passed...\n',class(Algorithm),Problem.M,Problem.D,class(Problem),Problem.FE/Problem.maxFE*100,Algorithm.metric.runtime);
    if Problem.FE >= Problem.maxFE
        if Algorithm.save < 0
            if isempty(Algorithm.metName)
                if Problem.M == 1
                    Algorithm.metName = {'Min_value','Feasible_rate'};
                elseif length(Algorithm.result{end}) >= size(Problem.optimum,1)
                    Algorithm.metName = {'HV','Feasible_rate'};
                else
                    Algorithm.metName = {'IGD','HV','GD','Feasible_rate'};
                end
            elseif ~iscell(Algorithm.metName)
                Algorithm.metName = {Algorithm.metName};
            end
            value = Algorithm.CalMetric(Algorithm.metName{1});
            figure('NumberTitle','off','Name',sprintf('%s : %.4e  Runtime : %.2fs',Algorithm.metName{1},value(end),Algorithm.CalMetric('runtime')));
            title(sprintf('%s on %s',class(Algorithm),class(Problem)),'Interpreter','none');
            top = uimenu(gcf,'Label','Data source');
            if Problem.M > 1
                uimenu(top,'Label','Population (obj.)','CallBack',{@(h,~,Pro,P)eval('Draw(gca);Pro.DrawObj(P);cb_menu(h);'),Problem,Algorithm.result{end}});
            end
            uimenu(top,'Label','Population (dec.)','CallBack',{@(h,~,Pro,P)eval('Draw(gca);Pro.DrawDec(P);cb_menu(h);'),Problem,Algorithm.result{end}});
            if Problem.M > 1
                uimenu(top,'Label','True Pareto front','CallBack',{@(h,~,P)eval('Draw(gca);Draw(P,{''\it f\rm_1'',''\it f\rm_2'',''\it f\rm_3''});cb_menu(h);'),Problem.optimum});
            end
            cellfun(@(s)uimenu(top,'Label',s,'CallBack',{@(h,~,A)eval('Draw(gca);Draw([cell2mat(A.result(:,1)),A.CalMetric(h.Label)],''-k.'',''LineWidth'',1.5,''MarkerSize'',10,{''Number of function evaluations'',strrep(h.Label,''_'','' ''),[]});cb_menu(h);'),Algorithm}),Algorithm.metName);
            set(top.Children(length(Algorithm.metName)),'Separator','on');
            top.Children(end).Callback{1}(top.Children(end),[],Problem,Algorithm.result{end});
        elseif Algorithm.save > 0
            for i = 1 : length(Algorithm.metName)
                Algorithm.CalMetric(Algorithm.metName{i});
            end
            result = Algorithm.result;
            metric = Algorithm.metric;
            folder = fullfile('Data',class(Algorithm));
            [~,~]  = mkdir(folder);
            file   = fullfile(folder,sprintf('%s_%s_M%d_D%d_',class(Algorithm),class(Problem),Problem.M,Problem.D));
            if isempty(Algorithm.run) 
                Algorithm.run = 1;
                while exist([file,num2str(Algorithm.run),'.mat'],'file') == 2
                    Algorithm.run = Algorithm.run + 1;
                end
            end
            save([file,num2str(Algorithm.run),'.mat'],'result','metric');
        end
    end
end

function cb_menu(h)
% Switch between the selected menu

    set(get(get(h,'Parent'),'Children'),'Checked','off');
    set(h,'Checked','on');
end