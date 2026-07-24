function generate_readme()
%GENERATE_README  Automatically analyze project dependencies and generate README.md
    rootPath = fileparts(mfilename('fullpath'));
    fprintf('Project root: %s\n', rootPath);
    fprintf('\n[1/5] Scanning project files...\n');
    [mFiles, slxFiles, mlxFiles, figFiles] = collectFiles(rootPath);
    allMFiles = mFiles; allFiles = [mFiles; slxFiles; mlxFiles; figFiles];
    fprintf('  Found: %d .m, %d .slx, %d .mlx, %d .fig\n', length(mFiles), length(slxFiles), length(mlxFiles), length(figFiles));
    fprintf('\n[2/5] Analyzing dependencies...\n');
    [prodList, simVerInfo] = analyzeDependencies(rootPath, allMFiles, slxFiles);
    fprintf('\n[3/5] Extracting Simulink model metadata...\n');
    if ~isempty(slxFiles)
        slxNames = keys(simVerInfo);
        for i = 1:length(slxNames)
            fprintf('  %s: ModelVersion=%s\n', slxNames{i}, simVerInfo(slxNames{i}));
        end
    end
    fprintf('\n[4/5] Identifying entry-point scripts...\n');
    mainEntries = identifyMainEntries(rootPath, mFiles);
    if isempty(mainEntries)
        fprintf('  No clear entry identified.\n');
    else
        fprintf('  Entry scripts (%d found):\n', length(mainEntries));
        for i = 1:length(mainEntries)
            fprintf('    %s\n', mainEntries{i});
        end
    end
    fprintf('\n[5/5] Generating README.md...\n');
    generateReadmeFile(rootPath, allFiles, prodList, simVerInfo, mainEntries);
    fprintf('\nDone! README.md at: %s\n', fullfile(rootPath, 'README.md'));
end

function [mFiles, slxFiles, mlxFiles, figFiles] = collectFiles(rootPath)
    mFiles = {}; slxFiles = {}; mlxFiles = {}; figFiles = {};
    items = dir(rootPath);
    for i = 1:length(items)
        if strcmp(items(i).name, '.') || strcmp(items(i).name, '..'); continue; end
        fullPath = fullfile(rootPath, items(i).name);
        if items(i).isdir
            [m, s, ml, f] = collectFiles(fullPath);
            mFiles = [mFiles; m]; slxFiles = [slxFiles; s];
            mlxFiles = [mlxFiles; ml]; figFiles = [figFiles; f];
        else
            [~, ~, ext] = fileparts(items(i).name);
            switch lower(ext)
                case '.m';   mFiles{end+1,1} = fullPath;
                case '.slx'; slxFiles{end+1,1} = fullPath;
                case '.mlx'; mlxFiles{end+1,1} = fullPath;
                case '.fig'; figFiles{end+1,1} = fullPath;
            end
        end
    end
end

function [prodList, simVerInfo] = analyzeDependencies(rootPath, mFiles, slxFiles)
    prodList = {};
    simVerInfo = containers.Map();
    if ~isempty(mFiles)
        try
            [~, products] = matlab.codetools.requiredFilesAndProducts(mFiles);
            for i = 1:length(products)
                name = products(i).Name;
                if strcmpi(name, 'MATLAB'); continue; end
                verStr = '';
                try
                    v = ver(name);
                    if ~isempty(v); verStr = sprintf('v%s', v.Version); end
                catch; end
                prodList{end+1,1} = struct('Name', name, 'Version', verStr);
            end
        catch ME
            fprintf('  [WARN] Dependency analysis failed: %s\n', ME.message);
        end
    end
    if ~isempty(slxFiles)
        hasSimulink = false;
        for i = 1:length(prodList)
            if strcmpi(prodList{i}.Name, 'Simulink'); hasSimulink = true; break; end
        end
        if ~hasSimulink
            verStr = '';
            try
                v = ver('Simulink');
                if ~isempty(v); verStr = sprintf('v%s', v.Version); end
            catch; end
            prodList{end+1,1} = struct('Name', 'Simulink', 'Version', verStr);
        end
        for i = 1:length(slxFiles)
            [~, name, ~] = fileparts(slxFiles{i});
            simVerInfo(name) = getSlxVersion(slxFiles{i});
        end
    end
    try
        if exist('SerialLink', 'class')
            hasRTB = false;
            for i = 1:length(prodList)
                if contains(lower(prodList{i}.Name), 'robotics'); hasRTB = true; break; end
            end
            if ~hasRTB
                prodList{end+1,1} = struct('Name', 'Robotics Toolbox for MATLAB (Peter Corke)', 'Version', 'v10.x (recommended)');
            end
        end
    catch; end
end

function versionStr = getSlxVersion(slxPath)
    versionStr = '';
    try
        info = Simulink.MDLInfo(slxPath);
        mv = info.ModelVersion; rn = info.ReleaseName;
        if ~isempty(mv)
            versionStr = mv;
            if ~isempty(rn); versionStr = sprintf('%s (%s)', mv, rn); end
        else; versionStr = rn; end
    catch
        try
            jar = java.util.jar.JarFile(slxPath);
            entry = jar.getEntry('simulink/blockdiagram.xml');
            if ~isempty(entry)
                stream = jar.getInputStream(entry);
                scanner = java.util.Scanner(stream).useDelimiter('\\A');
                if scanner.hasNext()
                    xmlStr = char(scanner.next());
                    mv = regexp(xmlStr, 'ModelVersion="([^"]+)"', 'tokens', 'once');
                    rn = regexp(xmlStr, 'ReleaseName="([^"]+)"', 'tokens', 'once');
                    if ~isempty(mv)
                        versionStr = mv{1};
                        if ~isempty(rn); versionStr = sprintf('%s (%s)', versionStr, rn{1}); end
                    end
                end
                stream.close();
            end
            jar.close();
        catch; end
    end
end

function mainEntries = identifyMainEntries(rootPath, mFiles)
    mainEntries = {};
    [~, rootFolderName, ~] = fileparts(rootPath);
    patterns = {sprintf('[\\\\/]main[^\\\\/]*\\\\.m$'), sprintf('[\\\\/](run|start|init)[^\\\\/]*\\\\.m$'), ...
        sprintf('[\\\\/]%s\\\\.m$', regexptranslate('escape', rootFolderName))};
    for pi = 1:length(patterns)
        matches = regexpi(mFiles, patterns{pi}, 'match');
        for i = 1:length(matches)
            if isempty(matches{i}); continue; end
            if isEntryPointScript(matches{i}{1})
                mainEntries{end+1} = matches{i}{1};
            end
        end
        if ~isempty(mainEntries); return; end
    end
    for i = 1:length(mFiles)
        if isEntryPointScript(mFiles{i}); mainEntries{end+1} = mFiles{i}; end
    end
end

function tf = isEntryPointScript(filePath)
    tf = false;
    try
        fid = fopen(filePath, 'r');
        if fid < 0; return; end
        firstLine = '';
        while isempty(strtrim(firstLine)) && ~feof(fid)
            firstLine = fgetl(fid);
        end
        fclose(fid);
        if isempty(firstLine) || strcmp(firstLine(1), '%'); return; end
        if ~strncmpi(strtrim(firstLine), 'function', 8); tf = true; end
    catch; end
end

function generateReadmeFile(rootPath, allFiles, prodList, simVerInfo, mainEntries)
    [~, projectName, ~] = fileparts(rootPath);
    [dirTree, fileList] = buildFileTree(rootPath, allFiles);
    lines = {};
    lines{end+1} = sprintf('# %s', projectName);
    lines{end+1} = ''; lines{end+1} = '> **MATLAB/Simulink Simulation and Control Algorithm Project**'; lines{end+1} = '';
    lines{end+1} = '---'; lines{end+1} = '';
    lines{end+1} = '## Project Description'; lines{end+1} = '';
    lines{end+1} = '<!-- TODO: add project description here -->'; lines{end+1} = '';
    lines{end+1} = 'This project contains MATLAB/Simulink simulation and control algorithm code.'; lines{end+1} = '';
    lines{end+1} = '---'; lines{end+1} = '';
    lines{end+1} = '## Dependencies'; lines{end+1} = '';
    lines{end+1} = 'The following MATLAB products and toolboxes are required:'; lines{end+1} = '';
    for i = 1:length(prodList)
        if ~isempty(prodList{i}.Version)
            lines{end+1} = sprintf('- **%s** (recommended: %s)', prodList{i}.Name, prodList{i}.Version);
        else; lines{end+1} = sprintf('- **%s**', prodList{i}.Name); end
    end
    lines{end+1} = '';
    if ~isempty(simVerInfo)
        slxNames = keys(simVerInfo);
        lines{end+1} = '### Simulink Model Versions'; lines{end+1} = '';
        for i = 1:length(slxNames)
            v = simVerInfo(slxNames{i});
            if isempty(v); lines{end+1} = sprintf('- `%s.slx`: (version info not available)', slxNames{i});
            else; lines{end+1} = sprintf('- `%s.slx`: **%s**', slxNames{i}, v); end
        end
        lines{end+1} = '';
    end
    lines{end+1} = '---'; lines{end+1} = '';
    lines{end+1} = '## Quick Start'; lines{end+1} = '';
    lines{end+1} = '### 1. Add Path'; lines{end+1} = '';
    lines{end+1} = '```matlab'; lines{end+1} = 'addpath(genpath(pwd));'; lines{end+1} = '```'; lines{end+1} = '';
    lines{end+1} = '### 2. Run Entry Script'; lines{end+1} = '';
    if ~isempty(mainEntries)
        lines{end+1} = 'Recommended entry scripts:'; lines{end+1} = '';
        lines{end+1} = '```matlab';
        for i = 1:length(mainEntries)
            [~, name, ~] = fileparts(mainEntries{i});
            lines{end+1} = sprintf("run('%s.m');", name);
        end
        lines{end+1} = '```';
    else; lines{end+1} = 'No entry script identified.'; end
    lines{end+1} = '';
    if ~isempty(simVerInfo)
        slxNames = keys(simVerInfo);
        lines{end+1} = '### 3. Open Simulink Models'; lines{end+1} = '';
        for i = 1:length(slxNames)
            lines{end+1} = '```matlab';
            lines{end+1} = sprintf("open('%s.slx');", slxNames{i});
            lines{end+1} = '```';
        end
        lines{end+1} = '';
    end
    lines{end+1} = '---'; lines{end+1} = '';
    lines{end+1} = '## File Structure'; lines{end+1} = '';
    lines{end+1} = '```'; lines{end+1} = dirTree; lines{end+1} = '```'; lines{end+1} = '';
    lines{end+1} = '### File Details'; lines{end+1} = '';
    lines{end+1} = fileList; lines{end+1} = '';
    lines{end+1} = '---'; lines{end+1} = '';
    lines{end+1} = '## Notes'; lines{end+1} = '';
    lines{end+1} = '1. **MATLAB version compatibility**: MATLAB R2020b or later recommended. Some features (Simulink.MDLInfo, matlab.codetools.requiredFilesAndProducts) require newer releases.';
    lines{end+1} = '2. **Robotics Toolbox**: This project depends on Peter Corke open-source [Robotics Toolbox for MATLAB](https://petercorke.com/toolboxes/robotics-toolbox/) and [Machine Vision Toolbox (MVTB)](https://petercorke.com/toolboxes/machine-vision-toolbox/). Ensure these are installed and on the MATLAB path.';
    idx = 3;
    if ~isempty(simVerInfo)
        slxNames = keys(simVerInfo);
        for i = 1:length(slxNames)
            lines{end+1} = sprintf('%d. **Simulink model version**: `%s.slx` was last saved in %s. Opening and saving in a newer version will upgrade the model format.', idx, slxNames{i}, simVerInfo(slxNames{i}));
            idx = idx + 1;
        end
    end
    lines{end+1} = sprintf('%d. **License**: Add appropriate open-source license (e.g., MIT, GPL) before publishing.', idx);
    lines{end+1} = '';
    lines{end+1} = '---'; lines{end+1} = '';
    lines{end+1} = sprintf('> This README.md was auto-generated by `generate_readme.m` on %s', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
    readmePath = fullfile(rootPath, 'README.md');
fid = fopen(readmePath, 'w');
    if fid < 0; error('Failed to create README.md.'); end
    for i = 1:length(lines)
        fprintf(fid, '%s\n', lines{i});
    end
    fclose(fid);
end

function [dirTree, fileList] = buildFileTree(rootPath, allFiles)
    rootLen = length(rootPath) + 1;
    relPaths = cell(size(allFiles));
    for i = 1:length(allFiles); relPaths{i} = allFiles{i}(rootLen:end); end
    mR = {}; sR = {}; mlR = {}; fR = {};
    for i = 1:length(allFiles)
        [~,~,ext] = fileparts(allFiles{i});
        switch lower(ext)
            case '.m'; mR{end+1}=relPaths{i};
            case '.slx'; sR{end+1}=relPaths{i};
            case '.mlx'; mlR{end+1}=relPaths{i};
            case '.fig'; fR{end+1}=relPaths{i};
        end
    end
    [~,rootName]=fileparts(rootPath);
    dirTree = sprintf('%s/\n', rootName);
    allR = [mR,sR,mlR,fR];
    dirMap = containers.Map();
    for i = 1:length(allR)
        f = allR{i};
        idx = max([strfind(f, '\'), strfind(f, '/')]);
        if isempty(idx); dn='.'; else; dn=f(1:idx-1); end
        dn = strrep(dn, '\', '/');
        if isKey(dirMap, dn); dirMap(dn)=[dirMap(dn);{f}]; else; dirMap(dn)={f}; end
    end
    dirNames = sort(keys(dirMap));
    ri = find(strcmp(dirNames, '.'));
    rFiles = {};
    if ~isempty(ri); rFiles=dirMap('.'); dirNames(ri)=[]; end
    for i = 1:length(rFiles); [~,n,ext]=fileparts(rFiles{i}); dirTree=sprintf('%s  %s%s\n',dirTree,n,ext); end
    for i = 1:length(dirNames)
        d = dirNames{i};
        parts = strsplit(d, '/');
        indent = repmat('  ',1,length(parts));
        dirTree = sprintf('%s%s%s/\n',dirTree,indent,parts{end});
        files = dirMap(d);
        for j = 1:length(files)
            [~,n,ext]=fileparts(files{j});
            si = repmat('  ',1,length(parts)+1);
            dirTree = sprintf('%s%s%s%s\n',dirTree,si,n,ext);
        end
    end
    fileList = '';
    if ~isempty(sR)
        fileList = sprintf('%s### Simulink Models\n\n',fileList);
        for i = 1:length(sR); [~,n,~]=fileparts(sR{i}); fileList=sprintf('%s- `%s.slx` - Simulink simulation model\n',fileList,n); end
        fileList = sprintf('%s\n',fileList);
    end
    if ~isempty(mR)
        fileList = sprintf('%s### MATLAB Scripts / Functions\n\n',fileList);
        for i = 1:length(mR); [~,n,~]=fileparts(mR{i}); d=guessDescription(n); fileList=sprintf('%s- `%s.m` - %s\n',fileList,n,d); end
        fileList = sprintf('%s\n',fileList);
    end
    if ~isempty(fR)
        fileList = sprintf('%s### Figures\n\n',fileList);
        for i = 1:length(fR); [~,n,~]=fileparts(fR{i}); fileList=sprintf('%s- `%s.fig` - Visualization figure\n',fileList,n); end
    end
end

function desc = guessDescription(name)
    n = lower(name);
    if contains(n, 'robot') || contains(n, 'cxg')
        desc = 'CXG robot model definition (DH parameters)';
    elseif contains(n, 'camera'); desc = 'Camera projection function (Simulink callback)';
    elseif contains(n, 'trprint'); desc = 'Homogeneous transform display utility';
    elseif contains(n, 'plot') || contains(n, 'out'); desc = 'Simulation result visualization script';
    elseif contains(n, 'generate_readme'); desc = 'Project documentation auto-generation tool';
    elseif contains(n, 'main') || contains(n, 'run') || contains(n, 'start') || contains(n, 'init')
        desc = 'Entry-point script';
    else; desc = 'MATLAB script or function';
    end
end
