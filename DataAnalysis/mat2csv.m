matFiles = dir('origindata/*.mat');

for k = 1:length(matFiles)
    baseFileName = matFiles(k).name;
    fullFileName = fullfile(matFiles(k).folder, baseFileName);

    % 检查文件名是否为 Data_NaN.mat
    if strcmp(baseFileName, 'Data_NaN.mat')
        % 重命名为 Data_100.mat
        newFileName = 'Data_100.mat';
        newFullFileName = fullfile(matFiles(k).folder, newFileName);
        movefile(fullFileName, newFullFileName);
        % 更新文件名变量
        baseFileName = newFileName;
        fullFileName = newFullFileName;
    end

    % 加载数据
    subData = load(fullFileName);
    Data = subData.Data;

    % 提取文件编号
    [~, name, ~] = fileparts(baseFileName);
    fileNumber = extractAfter(name, 'Data_');

    % 如果是100号文件，检查被试ID
    if strcmp(fileNumber, '100')
        % 假设被试ID存储在subinfo的第一个元素（根据数据结构调整索引）
        if isnan(Data.subinfo(1))
            Data.subinfo(1) = 100;
            % 保存修改后的数据回.mat文件
            save(fullFileName, 'Data');
        end
    end

    % 导出response和subinfo
    responseFileName = sprintf('data/csvdata/sub%s_response.csv', fileNumber);
    writetable(Data.response, responseFileName, 'WriteVariableNames', true, 'Encoding', 'UTF-8');

    infoFileName = sprintf('data/csvdata/sub%s_info.csv', fileNumber);
    writematrix(Data.subinfo, infoFileName, 'Delimiter', ',');
end