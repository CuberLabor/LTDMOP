classdef LTD3 < PROBLEM
% <multi> <real> <large/none> <dynamic>
% taut    --- 10   --- Generations per environment
% nt      --- 10   --- Time scaling factor
% starIter--- 0    --- First generation represented in reference sets
% maxIter --- 1000 --- Maximum number of generations
% LTD3: smooth multi-timescale dynamics on the DF7 spatial carrier.

    properties
        taut;
        nt;
        Optimums;
        starIter;
        maxIter;
        K;
        alph;
        name = 'LTD3';
    end
    methods
        function Setting(obj)
            [obj.taut,obj.nt,obj.starIter,obj.maxIter,obj.K,obj.alph] = ...
                obj.ParameterSet(10,10,0,1000,7,0.05);
            obj.maxFE = obj.N*obj.maxIter;
            obj.M = 2;
            if isempty(obj.D); obj.D = 10; end
            obj.lower = [1,zeros(1,obj.D-1)];
            obj.upper = [4, ones(1,obj.D-1)];
            obj.encoding = ones(1,obj.D);
        end

        function Population = Evaluation(obj,varargin)
            PopDec = obj.CalDec(varargin{1});
            PopObj = obj.CalObj(PopDec);
            PopCon = obj.CalCon(PopDec);
            Population = SOLUTION(PopDec,PopObj,PopCon, ...
                zeros(size(PopDec,1),1)+obj.FE);
            obj.FE = obj.FE+length(Population);
        end

        function PopObj = CalObj(obj,PopDec)
            environmentIndex = floor(obj.FE/obj.N/obj.taut);
            t = environmentIndex/obj.nt;
            a = LTDDynamicFactor('LTD3',t,environmentIndex);
            target = 1./(1+exp(a.*(PopDec(:,1)-2.5)));
            g = 1+sum((PopDec(:,2:end)-target).^2,2);
            % scale = 1+t;
            scale = 1 + 2 - abs(2 - mod(t,4));
            PopObj(:,1) = g.*scale./PopDec(:,1);
            PopObj(:,2) = g.*PopDec(:,1)./scale;
        end

        function R = GetOptimum(obj,N)
            firstEnvironment = floor(obj.starIter/obj.taut);
            lastEnvironment = floor((obj.maxIter-1)/obj.taut);
            environmentIndex = (firstEnvironment:lastEnvironment)';
            t = environmentIndex/obj.nt;
            x = linspace(1,4,N)';
            obj.Optimums = cell(length(t),2);
            % for i = 1:length(t)
            %     obj.Optimums(i,:) = {environmentIndex(i), ...
            %         [(1+t(i))./x,x./(1+t(i))]};
            % end

            spatialTime = 2 - abs(2 - mod(t,4));
            for i = 1:length(t)
                scale = 1 + spatialTime(i);
                obj.Optimums(i,:) = {environmentIndex(i), ...
                    [scale./x,x./scale]};
            end
            R = cat(1,obj.Optimums{:,2});
        end

        function score = CalMetric(obj,metName,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            [change,allEnvironment] = metricState(obj,environmentIndex);
            Scores = zeros(1,length(change)-1);
            for i = 1:length(Scores)
                subPop = Population(change(i)+1:change(i+1));
                index = find(environmentIndex(change(i)+1)==allEnvironment,1);
                Scores(i) = feval(metName,subPop,obj.Optimums{index,2});
            end
            score = mean(Scores);
        end

        function score = CalMetric2(obj,metName,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            [change,allEnvironment] = metricState(obj,environmentIndex);
            Scores = zeros(1,length(change)-1);
            for i = 1:length(Scores)
                subPop = Population(change(i)+1:change(i+1));
                index = find(environmentIndex(change(i)+1)==allEnvironment,1);
                Scores(i) = feval(metName,subPop,obj.Optimums{index,2});
            end
            score = mean(Scores);
            if length(Scores) > 1; score = Scores; end
        end

        function DrawObj(obj,Population)
            environmentIndex = floor(Population.adds/obj.N/obj.taut);
            [change,allEnvironment] = metricState(obj,environmentIndex);
            tempStream = RandStream('mlfg6331_64','Seed',2);
            for i = 1:length(change)-1
                color = rand(tempStream,1,3);
                index = find(environmentIndex(change(i)+1)==allEnvironment,1);
                offset = (i-1)*0.1;
                Draw(Population(change(i)+1:change(i+1)).objs+offset, ...
                    'o','MarkerSize',5,'Markerfacecolor',sqrt(color), ...
                    'Markeredgecolor',color,{'\it f\rm_1','\it f\rm_2',[]});
                Draw(obj.Optimums{index,2}+offset,'-', ...
                    'LineWidth',1,'Color',color);
            end
        end
    end
end

function [change,allEnvironment] = metricState(obj,environmentIndex)
    environmentIndex = environmentIndex(:);
    change = [0;find(environmentIndex(1:end-1)~=environmentIndex(2:end)); ...
        length(environmentIndex)];
    allEnvironment = cell2mat(obj.Optimums(:,1));
end
