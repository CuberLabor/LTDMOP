function varargout = platemo(varargin)
%PLATEMO  Launch the SF-LTDMOEA edition of PlatEMO or run a benchmark.
%   platemo
%   [X,F,C] = platemo('problem',@LTDSC0,'N',100,'maxIter',1000);
%   [X,F,C] = platemo('algorithm',{@SF_LTDMOEA,7,0.09}, ...
%                     'problem',{@LTD5,10,10,1000},'M',3,'D',12);
%   Cell parameters are {algorithm,K,alph} and {problem,taut,nt,maxIter}.
%   The original {problem,taut,nt,0,maxIter} form is also accepted.
%   With outputs, each block of N rows is the final population of one
%   environment, in chronological order. Set rng before calling to repeat a run.

%------------------------------- Copyright --------------------------------
% Copyright (c) 2024 BIMK Group. You are free to use the PlatEMO for
% research purposes. All publications which use this platform or any code
% in the platform should acknowledge the use of "PlatEMO" and reference "Ye
% Tian, Ran Cheng, Xingyi Zhang, and Yaochu Jin, PlatEMO: A MATLAB platform
% for evolutionary multi-objective optimization [educational forum], IEEE
% Computational Intelligence Magazine, 2017, 12(4): 73-87".
%--------------------------------------------------------------------------

    cd(fileparts(mfilename('fullpath')));
    addpath(genpath(cd));
    if isempty(varargin)
        rng('shuffle');
        if verLessThan('matlab','9.9')
            errordlg('Fail to create the GUI of PlatEMO since the version for MATLAB is lower than R2020b. You can use PlatEMO without GUI by calling platemo() with parameters.','Error','modal');
        else
            try
                app = GUI();
                if nargout > 0; varargout{1} = app; end
            catch err
                errordlg('Fail to create the GUI, please make sure all the folders of PlatEMO have been added to search path.','Error','modal');
                rethrow(err);
            end
        end
    else
        if verLessThan('matlab','9.4')
            error('Fail to use PlatEMO since the version for MATLAB is lower than R2018a. Please update your MATLAB software.');
        else
            varargin = ltdArguments(varargin);
            [PRO,input] = getSetting(varargin);
            Problem     = PRO(input{:});
            [ALG,input] = getSetting(varargin,Problem);
            if nargout > 0
                if ~any(strcmp(input(1:2:end),'outputFcn'))
                    input = [input,{'outputFcn',@(~,~)[]}];
                end
                Algorithm = ALG(input{:},'save',0);
            else
                Algorithm = ALG(input{:});
            end
            Algorithm.Solve(Problem);
            if nargout > 0
                P = Algorithm.result{end};
                varargout = {P.decs,P.objs,P.cons};
            end
        end
    end
end

function [name,Setting] = getSetting(Setting,Pro)
    isStr = find(cellfun(@ischar,Setting(1:end-1))&~cellfun(@isempty,Setting(2:end)));
    if nargin > 1
        index = isStr(find(strcmp(Setting(isStr),'algorithm'),1)) + 1;
        if isempty(index)
            name = @SF_LTDMOEA;
        elseif iscell(Setting{index})
            name    = Setting{index}{1};
            Setting = [Setting,{'parameter'},{Setting{index}(2:end)}];
        else
            name = Setting{index};
        end
    else
        index = isStr(find(strcmp(Setting(isStr),'problem'),1)) + 1;
        if isempty(index)
            name = @LTD1;
        elseif iscell(Setting{index})
            name    = Setting{index}{1};
            Setting = [Setting,{'parameter'},{Setting{index}(2:end)}];
        else
            name = Setting{index};
        end
    end
end

function args = ltdArguments(args)
% Map the public names and parameters to the original PlatEMO cell syntax.
    assert(mod(numel(args),2) == 0,'Expected name/value pairs.');
    names = {'algorithm','problem','K','alph','taut','nt','maxIter'};
    values = {@SF_LTDMOEA,@LTD1,[],[],[],[],[]};
    for i = 1:numel(names)
        index = find(strcmpi(args(1:2:end),names{i}));
        assert(numel(index) <= 1,'Specify each parameter only once.');
        if ~isempty(index)
            values{i} = args{2*index};
            args(2*index-1:2*index) = [];
        end
    end
    [alg,ap] = component(values{1},values(3:4));
    if iscell(values{2}) && numel(values{2}) == 5
        % The original benchmark signature includes the starting generation.
        assert(isempty(values{2}{4}) || isequal(values{2}{4},0), ...
            'This version starts at generation 0.');
        values{2}(4) = [];
    end
    [pro,pp] = component(values{2},values(5:7));
    assert(strcmp(alg,'SF_LTDMOEA'),'This package includes only SF-LTDMOEA.');
    assert(~isempty(regexp(pro,'^LTD([1-5]|SC[0-5])$','once')), ...
        'Choose LTD1 to LTD5 or LTD-SC0 to LTD-SC5.');
    % The third internal problem parameter is starIter. Start at zero.
    args = [args,{'algorithm',{str2func(alg),ap{:}}, ...
                  'problem',{str2func(pro),pp{1},pp{2},0,pp{3}}}];
end

function [name,params] = component(spec,params)
    if iscell(spec)
        assert(~isempty(spec) && numel(spec) <= numel(params)+1,'Invalid parameter count.');
        for i = 2:numel(spec)
            assert(isempty(params{i-1}),'Specify each parameter only once.');
            params{i-1} = spec{i};
        end
        spec = spec{1};
    end
    if isa(spec,'function_handle')
        name = func2str(spec);
    else
        name = char(spec);
    end
    name = strrep(strrep(name,'SF-LTDMOEA','SF_LTDMOEA'),'LTD-SC','LTDSC');
end
