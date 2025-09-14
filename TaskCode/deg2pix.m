function pixs=deg2pix(degree,inch,ratio,pwidth,vdist) 
% parameters: degree, inch (monitor size), pwidth (width in pixels), 
% vdist: viewsing distance 
screenWidth = inch*2.54*ratio/sqrt(1+ratio^2);  % calculate screen width in cm 
pix=screenWidth/pwidth; %wRect(3); %calculates the size of a pixel in cm  
pixs = round(2*tan((degree/2)*pi/180) * vdist / pix); 
