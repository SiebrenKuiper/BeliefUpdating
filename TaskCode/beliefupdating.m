
%% 1. PTB 初始环境设置
%% 1.1 preference、颜色、键盘鼠标键值、屏幕等设置；
%clc;clear;
Screen('Preference','SkipSyncTests', 1);warning('off'); InitializeMatlabOpenGL; backcolor=[0 0 0]; 
Screen('Preference','TextEncodingLocale','UTF-8');
%% 1.2 被试信息收集
prompt = {'被试编号:','性别[1 = 男性, 0= 女性]：','年龄[仅数字]：','主利手[1 = 左利手,2 = 右利手]：'};
title = '被试信息收集'; definput = {'001','1','18','2'}; Subinfo=inputdlg(prompt,title,[1 70],definput,'on');
Subinfo=Subinfo';Subinfo=str2double(Subinfo);HideCursor; 
vartypes={'double','double','double','double'};varnames={'被试编号:','性别[1 = 男性, 0 = 女性]：','年龄[仅数字]：','主利手[1 = 左利手,2 = 右利手]：'};
SubinfoTable=table('Size',[1,4],'VariableTypes',vartypes,'VariableNames',varnames);
SubinfoTable{1,:}=Subinfo;%将被试信息储存为table类型，方便后续使用
%% 1.3 打开窗口，获得窗口指针、窗口大小、中心坐标、刷新时间等参数
screens=Screen('Screens'); screenNumber=max(screens); [win,wsize] = Screen('OpenWindow',screenNumber,backcolor);%,[700 100 1800 900]); 
Screen('TextFont',win,'Simsun');cx = wsize(3)/2; cy = wsize(4)/2; flipIntv=Screen('GetFlipInterval', win); slack=flipIntv/2; 
Screen('BlendFunction',win,GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA);Priority(MaxPriority(win));
%% 2.流程开始前的准备工作
%% 2.1 定义视觉刺激大小，呈现位置，刺激颜色
pixs=deg2pix(1,24,16/9,1920,60);
%定义24英寸16/9尺寸电脑，分辨率1920*1080，人眼距离屏幕60cm情况下1°视角对应的屏幕像素值大小。
wwidth=0.07*pixs;wlength=0.3*pixs;placeofwatch=[cx-wlength,cx+wlength,cx,cx;cy,cy,cy-wlength,cy+wlength];
%定义注视交叉宽度和长度%定义注视交叉的起始横纵坐标%定义反应按键
n1=KbName('1!');n2=KbName('2@');n3=KbName('3#');n4=KbName('4$');n5=KbName('5%');n6=KbName('6^');f=KbName('f');j=KbName('j');space=KbName('space');esc=KbName('esc');
formatSpec='%03.0f';%输出格式为宽度为3，保留0位小数，不足用0补齐，类型为浮点数
subID=num2str(Subinfo(1,1),formatSpec);%将被试编号保存成为字符，方便保存Data和SubinfoTable时重命名添加被试编号信息
Data_subID=append('Data','_',subID,'.mat');%设定Data保存的名称为"Data_'被试编号'.mat"，这样不同被试之间就不会搞混了
%% 2.1.2 准备指导语与接受语
%读取指导语和结束语以及生活事件
load('bu.mat');load('bu1.mat');buindex=zeros(94,1);
for aa=1:94
    buindex(aa,1)=Screen('MakeTexture',win,imread(bu{aa,1}));%buindex储存所有图片的句柄值
end
%% 3.练习环节
Screen('DrawTexture',win,buindex(86));Screen('Flip',win);[~, ~, keyCode] = KbCheck;   %呈现指导语ins1
while keyCode(space)~=1 
    [~, ~, keyCode] = KbCheck;WaitSecs(0.05);
end
for i=buindex(82):buindex(85) %呈现举例的生活事件
    Screen('DrawTexture',win,i,[]);Screen('Flip',win);WaitSecs(3);
end
Screen('DrawTexture',win,buindex(87));Screen('Flip',win);[~, ~, keyCode] = KbCheck;   %呈现指导语lx1
while keyCode(space)~=1 
    [~, ~, keyCode] = KbCheck;WaitSecs(0.05);
end
op=50;p=join([num2str(op),'%']);cx1=cx;iskeydown=0;[~, ~, keyCode] = KbCheck;
while keyCode(space)==0   %呈现一个进度条,左右滑动调整进度值
    [~, ~, keyCode] = KbCheck;
    if keyCode(f)==1 || keyCode(j)==1
        if op<77 && op >9
            if keyCode(f)==1
                cx1=cx1-wsize(3)/200;op=op-1;p=join([num2str(op),'%']);
            elseif keyCode(j)==1
                cx1=cx1+wsize(3)/200;op=op+1;p=join([num2str(op),'%']);
            end
        elseif op==77
            if keyCode(f)==1
                cx1=cx1-wsize(3)/200;op=op-1;p=join([num2str(op),'%']);
            end
        elseif op ==9
            if keyCode(j)==1
                cx1=cx1+wsize(3)/200;op=op+1;p=join([num2str(op),'%']);
            end
        end
    end
    Screen('DrawTexture',win,buindex(88),[]);Screen('TextSize',win,round(1.3*pixs));
    Screen('Drawline',win,[255 255 255],wsize(3)/4,wsize(4)*12/20+0.7*pixs,wsize(3)*3/4,wsize(4)*12/20+0.7*pixs,5);
    Screen('Drawline',win,[255 0 0],cx1,wsize(4)*12/20+0.2*pixs,cx1,wsize(4)*12/20+1.2*pixs,10);
    Screen('DrawText',win,double('9%'),wsize(3)/4,wsize(4)*12/20-1.4*pixs,[255 0 0]);Screen('DrawText',win,double('77%'),wsize(3)*3/4,wsize(4)*12/20-1.4*pixs,[255 0 0]);
    Screen('DrawText',win,p,cx1-1*pixs,wsize(4)*12/20-1.4*pixs,[255 0 0]);
    Screen('Flip',win);WaitSecs(0.03);
end
while iskeydown==0 %呈现自信心选项，选中后用红框突出显示0.25s
    [~, ~, keyCode] = KbCheck;
    Screen('DrawTexture',win,buindex(89),[]);
    Screen('DrawText',win,'1',cx-3.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
    Screen('DrawText',win,'2',cx-1.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
    Screen('DrawText',win,'3',cx+0.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
    Screen('DrawText',win,'4',cx+2.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
    if keyCode(n1)==1
        Screen('FrameRect',win,[255 0 0],[cx-3.8*pixs,wsize(4)*2/3-2.4*pixs,cx-2.6*pixs,wsize(4)*2/3-pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25);iskeydown=1;
    elseif keyCode(n2)==1
        Screen('FrameRect',win,[255 0 0],[cx-1.8*pixs,wsize(4)*2/3-2.4*pixs,cx-0.6*pixs,wsize(4)*2/3-pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25);iskeydown=1;
    elseif keyCode(n3)==1
        Screen('FrameRect',win,[255 0 0],[cx+0.2*pixs,wsize(4)*2/3-2.4*pixs,cx+1.4*pixs,wsize(4)*2/3-pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25);iskeydown=1;
    elseif keyCode(n4)==1
        Screen('FrameRect',win,[255 0 0],[cx+2.2*pixs,wsize(4)*2/3-2.4*pixs,cx+3.4*pixs,wsize(4)*2/3-pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25); iskeydown=1;
    else
        Screen('Flip',win);
    end
end
rp1=26;rp1=join([num2str(rp1),' %']);Screen('TextSize',win,round(1.3*pixs));
for ii=[buindex(90),buindex(91)] %呈现真实概率
    Screen('DrawTexture',win,ii,[]);
    if ii==buindex(90)
        Screen('DrawText',win,rp1,cx-pixs,wsize(4)*2/3-1.0*pixs,[255 0 0]);Screen('DrawText',win,double('真实概率:'),cx-2.3*pixs,wsize(4)*2/3-2.5*pixs,[255 255 255]);
    end
    Screen('Flip',win);
    [~, ~, keyCode] = KbCheck;
    while keyCode(space)==0
        [~, ~, keyCode] = KbCheck;
    end
    WaitSecs(0.5);
end
%% 4.正式实验
for session=1:4
    for cc=1:80 %80个事件
        if session==2 && cc==1 %第二轮估计之前，呈现指导语并要求被试休息
            Screen('DrawTexture',win,buindex(92),[]);T_break=Screen('Flip',win);[~, ~, keyCode] = KbCheck;
            while keyCode(space)==0 || GetSecs-T_break<=10 %强制休息1分钟
                [~, ~, keyCode] = KbCheck;
                WaitSecs(0.1);
            end
        elseif session==3 && cc==1 %第三回合记忆测试，呈现指导语
            Screen('DrawTexture',win,buindex(93),[]);T_break=Screen('Flip',win);[~, ~, keyCode] = KbCheck;
            while keyCode(space)==0 || GetSecs-T_break<=10 %强制休息1分钟
                [~, ~, keyCode] = KbCheck;
                WaitSecs(0.1);
            end
        elseif session==4 && cc==1 %第四回合，呈现真实概率要求被试报告接受度
            Screen('DrawTexture',win,buindex(94),[]);T_break=Screen('Flip',win);[~, ~, keyCode] = KbCheck;
            while keyCode(space)==0 || GetSecs-T_break<=10 %强制休息1分钟
                [~, ~, keyCode] = KbCheck;
                WaitSecs(0.1);
            end
        end
        Screen('Drawlines',win,placeofwatch,wwidth,[255 255 255],[0 0],2);Screen('Flip',win);WaitSecs(1);%注视点
        if session ==1 || session==2 %前两轮估计，呈现事件并进行概率估计
            Screen('DrawTexture',win,buindex(cc),[]);Screen('Flip',win);WaitSecs(2);%事件呈现2s，然后进行评估
            op=50;p=join([num2str(op),'%']);cx1=cx;[~, ~, keyCode] = KbCheck;T0=GetSecs;
            while keyCode(space)==0 && GetSecs-T0<=10 %呈现一个进度条,左右滑动调整进度值，最多10s
                [~, ~, keyCode] = KbCheck;
                if keyCode(f)==1 || keyCode(j)==1
                    if op<77 && op >9
                        if keyCode(f)==1
                            cx1=cx1-wsize(3)/200;op=op-1;p=join([num2str(op),'%']);
                        elseif keyCode(j)==1
                            cx1=cx1+wsize(3)/200;op=op+1;p=join([num2str(op),'%']);
                        end
                    elseif op==77
                        if keyCode(f)==1
                            cx1=cx1-wsize(3)/200;op=op-1;p=join([num2str(op),'%']);
                        end
                    elseif op ==9
                        if keyCode(j)==1
                            cx1=cx1+wsize(3)/200;op=op+1;p=join([num2str(op),'%']);
                        end
                    end
                end
                Screen('DrawTexture',win,buindex(cc),[]);Screen('TextSize',win,round(1.3*pixs));
                Screen('DrawText',win,double('概率评估：'),cx-2.5*1.3*pixs,wsize(4)/3-0.7*pixs,[255 255 255]);
                Screen('Drawline',win,[255 255 255],wsize(3)/4,wsize(4)*12/20+0.7*pixs,wsize(3)*3/4,wsize(4)*12/20+0.7*pixs,5);
                Screen('Drawline',win,[255 0 0],cx1,wsize(4)*12/20+0.2*pixs,cx1,wsize(4)*12/20+1.2*pixs,10);
                Screen('DrawText',win,double('9%'),wsize(3)/4,wsize(4)*12/20-1.4*pixs,[255 0 0]);Screen('DrawText',win,double('77%'),wsize(3)*3/4,wsize(4)*12/20-1.4*pixs,[255 0 0]);
                Screen('DrawText',win,p,cx1-1*pixs,wsize(4)*12/20-1.4*pixs,[255 0 0]);
                Screen('Flip',win);WaitSecs(0.05);
            end
            T1=GetSecs;bu1{cc,session*4+1}=T1-T0-0.05;bu1{cc,session*4}=op;
            T3=GetSecs;iskeydown=0;
            while iskeydown==0 && GetSecs-T3<=4%呈现自信心选项，选中后用红框突出显示0.25s
                [~, ~, keyCode] = KbCheck;
                Screen('DrawTexture',win,buindex(81),[]);Screen('TextSize',win,round(1.3*pixs));
                Screen('DrawText',win,'1',cx-3.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
                Screen('DrawText',win,'2',cx-1.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
                Screen('DrawText',win,'3',cx+0.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
                Screen('DrawText',win,'4',cx+2.5*pixs,wsize(4)*2/3-2.2*pixs,[255 255 255]);
                if keyCode(n1)==1
                    Screen('FrameRect',win,[255 0 0],[cx-3.8*pixs,wsize(4)*2/3-2.4*pixs,cx-2.6*pixs,wsize(4)*2/3-pixs],0.2*pixs);T4=Screen('Flip',win);WaitSecs(0.25);iskeydown=1;bu1{cc,4*session+2}=1;
                elseif keyCode(n2)==1
                    Screen('FrameRect',win,[255 0 0],[cx-1.8*pixs,wsize(4)*2/3-2.4*pixs,cx-0.6*pixs,wsize(4)*2/3-1.0*pixs],0.2*pixs);T4=Screen('Flip',win);WaitSecs(0.25);iskeydown=1;bu1{cc,4*session+2}=2;
                elseif keyCode(n3)==1
                    Screen('FrameRect',win,[255 0 0],[cx+0.2*pixs,wsize(4)*2/3-2.4*pixs,cx+1.4*pixs,wsize(4)*2/3-1.0*pixs],0.2*pixs);T4=Screen('Flip',win);WaitSecs(0.25);iskeydown=1;bu1{cc,4*session+2}=3;
                elseif keyCode(n4)==1
                    Screen('FrameRect',win,[255 0 0],[cx+2.2*pixs,wsize(4)*2/3-2.4*pixs,cx+3.4*pixs,wsize(4)*2/3-1.0*pixs],0.2*pixs);T4=Screen('Flip',win);WaitSecs(0.25); iskeydown=1;bu1{cc,4*session+2}=4;
                else
                    T4=Screen('Flip',win);
                end
            end
            bu1{cc,session*4+3}=T4-T3;
        end
        if session==1   %第一次估计时，呈现真实概率
            Screen('Drawlines',win,placeofwatch,wwidth,[255 255 255],[0 0],2);Screen('Flip',win);WaitSecs(1);%注视点
            rp1=bu1.("真实概率")(cc,1);rp1=join([num2str(rp1),' %']);Screen('DrawTexture',win,buindex(cc),[]);%真实概率
            Screen('DrawText',win,rp1,cx-pixs,wsize(4)*2/3-1.0*pixs,[255 0 0]);Screen('DrawText',win,double('真实概率:'),cx-2.3*pixs,wsize(4)*2/3-2.5*pixs,[255 255 255]);
            Screen('Flip',win);WaitSecs(2);
        elseif session==3 || session==4   
            Screen('Drawlines',win,placeofwatch,wwidth,[255 255 255],[0 0],2);Screen('Flip',win);WaitSecs(1);%注视点
            if session==3 %第三轮估计时，要求回忆真实概率以及报告接受度
                op=50;p=join([num2str(op),'%']);cx1=cx;[~, ~, keyCode] = KbCheck;TT=GetSecs;
                while keyCode(space)==0 && GetSecs-TT<=10 %回忆真实概率，最多10s
                    [~, ~, keyCode] = KbCheck;
                    if keyCode(f)==1 || keyCode(j)==1
                        if op<77 && op >9
                            if keyCode(f)==1
                                cx1=cx1-wsize(3)/200;op=op-1;p=join([num2str(op),'%']);
                            elseif keyCode(j)==1
                                cx1=cx1+wsize(3)/200;op=op+1;p=join([num2str(op),'%']);
                            end
                        elseif op==77
                            if keyCode(f)==1
                                cx1=cx1-wsize(3)/200;op=op-1;p=join([num2str(op),'%']);
                            end
                        elseif op ==9
                            if keyCode(j)==1
                                cx1=cx1+wsize(3)/200;op=op+1;p=join([num2str(op),'%']);
                            end
                        end
                    end
                    Screen('DrawTexture',win,buindex(cc),[]);Screen('TextSize',win,round(1.3*pixs));
                    Screen('Drawline',win,[255 255 255],wsize(3)/4,wsize(4)*12/20+0.7*pixs,wsize(3)*3/4,wsize(4)*12/20+0.7*pixs,5);
                    Screen('Drawline',win,[255 0 0],cx1,wsize(4)*12/20+0.2*pixs,cx1,wsize(4)*12/20+1.2*pixs,10);
                    Screen('DrawText',win,double('9%'),wsize(3)/4,wsize(4)*12/20-1.4*pixs,[255 0 0]);Screen('DrawText',win,double('77%'),wsize(3)*3/4,wsize(4)*12/20-1.4*pixs,[255 0 0]);
                    Screen('DrawText',win,double('回忆真实概率：'),cx-3.5*1.3*pixs,wsize(4)/3-0.7*pixs,[255 255 255]);
                    Screen('DrawText',win,p,cx1-1*pixs,wsize(4)*12/20-1.4*pixs,[255 0 0]);
                    Screen('Flip',win);WaitSecs(0.03);
                end
                bu1.("真实概率回忆")(cc,1)=op;
            end
                iskeydown=0;TTM=GetSecs;
                while iskeydown==0 && GetSecs-TTM<=4 %回忆真实概率后回答自信心/呈现真实概率，要求被试回答接受度
                    if session==4 %第四轮估计，要求被试给出
                        Screen('DrawTexture',win,buindex(cc),[]);
                        [~, ~, keyCode] = KbCheck;
                        rp1=bu1.("真实概率")(cc,1);rp1=join([num2str(rp1),' %']);%真实概率
                        Screen('DrawText',win,rp1,cx-pixs,wsize(4)*2/3-1.0*pixs,[255 0 0]);Screen('DrawText',win,double('真实概率:'),cx-2.3*pixs,wsize(4)*2/3-2.5*pixs,[255 255 255]);
                        Screen('DrawText',win,double('报告接受度：'),cx-3*1.3*pixs,wsize(4)/3-0.7*pixs,[255 255 255]);
                    elseif session==3
                        Screen('DrawTexture',win,buindex(81),[]);Screen('TextSize',win,round(1.3*pixs));
                        [~, ~, keyCode] = KbCheck;
                    end
                    Screen('DrawText',win,'1',cx-3.5*pixs,wsize(4)*3/4-2.2*pixs,[255 255 255]);Screen('DrawText',win,'2',cx-1.5*pixs,wsize(4)*3/4-2.2*pixs,[255 255 255]);
                    Screen('DrawText',win,'3',cx+0.5*pixs,wsize(4)*3/4-2.2*pixs,[255 255 255]);Screen('DrawText',win,'4',cx+2.5*pixs,wsize(4)*3/4-2.2*pixs,[255 255 255]);
                    if keyCode(n1)==1
                        Screen('FrameRect',win,[255 0 0],[cx-3.8*pixs,wsize(4)*3/4-2.4*pixs,cx-2.6*pixs,wsize(4)*3/4-1.1*pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25);iskeydown=1;bu1{cc,10+session}=1;
                    elseif keyCode(n2)==1
                        Screen('FrameRect',win,[255 0 0],[cx-1.8*pixs,wsize(4)*3/4-2.4*pixs,cx-0.6*pixs,wsize(4)*3/4-1.1*pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25);iskeydown=1;bu1{cc,10+session}=2;
                    elseif keyCode(n3)==1
                        Screen('FrameRect',win,[255 0 0],[cx+0.2*pixs,wsize(4)*3/4-2.4*pixs,cx+1.4*pixs,wsize(4)*3/4-1.1*pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25);iskeydown=1;bu1{cc,10+session}=3;
                    elseif keyCode(n4)==1
                        Screen('FrameRect',win,[255 0 0],[cx+2.2*pixs,wsize(4)*3/4-2.4*pixs,cx+3.4*pixs,wsize(4)*3/4-1.1*pixs],0.2*pixs);Screen('Flip',win);WaitSecs(0.25);iskeydown=1;bu1{cc,10+session}=4;
                    else
                        Screen('Flip',win);
                    end
                end
        end
    end
end
sca;
Data.subinfo=Subinfo;Data.response=bu1;
save(Data_subID,'Data','-mat');



