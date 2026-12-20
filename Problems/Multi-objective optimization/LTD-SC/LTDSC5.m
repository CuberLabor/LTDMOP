classdef LTDSC5 < PROBLEM
% <multi> <real> <large/none> <dynamic>
% LTDSC5: LTD5 regime switching on the unified LTD1 spatial carrier.
% Independent clocks drive POS translation and POF shape, respectively.
% taut    --- 10   --- Generations per environment
% nt      --- 10   --- Time scaling factor
% starIter--- 0    --- First generation represented in reference sets
% maxIter --- 1000 --- Maximum number of generations

    properties
        taut;
        nt;
        Optimums;
        starIter;
        maxIter;
        K;
        alph;
        name = 'LTDSC5';
    end
    methods
        function Setting(obj)
            [obj.taut,obj.nt,obj.starIter,obj.maxIter,obj.K,obj.alph] = ...
                obj.ParameterSet(10,10,0,1000,5,0.1);
            obj.maxFE = obj.N*obj.maxIter;
            obj.M = 2;
            if isempty(obj.D); obj.D = 10; end
            obj.lower = [0,-ones(1,obj.D-1)];
            obj.upper = [1, ones(1,obj.D-1)];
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
            factors = LTDSCFactors(t,environmentIndex);
            G = factors(1);
            H = factors(2);
            g = 1+sum((PopDec(:,2:end)-G).^2,2);
            PopObj(:,1) = PopDec(:,1);
            PopObj(:,2) = g.*(1-(PopObj(:,1)./g).^H);
        end

        function R = GetOptimum(obj,N)
            firstEnvironment = floor(obj.starIter/obj.taut);
            lastEnvironment = floor((obj.maxIter-1)/obj.taut);
            environmentIndex = (firstEnvironment:lastEnvironment)';
            t = environmentIndex/obj.nt;
            factors = LTDSCFactors(t,environmentIndex);
            H = factors(:,2);
            x = linspace(0,1,N)';
            obj.Optimums = cell(length(H),2);
            for i = 1:length(H)
                obj.Optimums(i,:) = {environmentIndex(i),[x,1-x.^H(i)]};
            end
            R = cat(1,obj.Optimums{:,2});
        end

        function R = GetPF(obj)
            R = obj.GetOptimum(100);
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

function factors = LTDSCFactors(t,environmentIndex)
    clocks = LTDDynamicFactor('LTD5',t,environmentIndex);
    positionSignal = sin(0.25.*pi.*clocks(:,1));
    shapeSignal = sin(0.25.*pi.*clocks(:,2));
    factors = [positionSignal,0.75.*shapeSignal+1.25];
end

function [change,allEnvironment] = metricState(obj,environmentIndex)
    environmentIndex = environmentIndex(:);
    change = [0;find(environmentIndex(1:end-1)~=environmentIndex(2:end)); ...
        length(environmentIndex)];
    allEnvironment = cell2mat(obj.Optimums(:,1));
end
