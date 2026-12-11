function model = build_viterbi_model()
% Rebuild the Simulink demo from source. Keep this folder on the MATLAB path.
model = 'viterbi_frame_demo';
folder = fileparts(mfilename('fullpath'));
if bdIsLoaded(model)
    assert(strcmp(get_param(model,'Dirty'),'off'), ...
        'Save or close your edits to %s before rebuilding it.',model);
    close_system(model,0);
end
new_system(model);
set_param(model,'Solver','FixedStepDiscrete','FixedStep','1', ...
    'StopTime','0','ReturnWorkspaceOutputs','on');
add_block('simulink/Sources/Constant',[model '/Payload'], ...
    'Value','[1;0;1;1;0;0;1;0;0;1;1;0;1;0;0;1]', ...
    'OutDataTypeStr','boolean','SampleTime','1','Position',[30 85 90 115]);
add_block('simulink/User-Defined Functions/MATLAB Function',[model '/Encoder'], ...
    'Position',[140 75 240 125]);
add_block('simulink/Logic and Bit Operations/Logical Operator',[model '/Bit Flip'], ...
    'Operator','XOR','Inputs','2','Position',[305 80 355 120]);
add_block('simulink/Sources/Constant',[model '/Error Mask'], ...
    'Value','[false(6,1);true;false(29,1)]', ...
    'OutDataTypeStr','boolean','SampleTime','1','Position',[140 155 240 185]);
add_block('simulink/User-Defined Functions/MATLAB Function',[model '/Decoder'], ...
    'Position',[410 75 515 125]);
add_block('simulink/Sinks/To Workspace',[model '/Decoded Payload'], ...
    'VariableName','decoded_payload','SaveFormat','Timeseries', ...
    'Position',[575 85 695 115]);

charts = sfroot;
encoder = charts.find('-isa','Stateflow.EMChart','Path',[model '/Encoder']);
encoder.Script = fileread(fullfile(folder,'conv_encode.m'));
decoder = charts.find('-isa','Stateflow.EMChart','Path',[model '/Decoder']);
decoder.Script = fileread(fullfile(folder,'viterbi_decode.m'));
add_line(model,'Payload/1','Encoder/1');
add_line(model,'Encoder/1','Bit Flip/1');
add_line(model,'Error Mask/1','Bit Flip/2');
add_line(model,'Bit Flip/1','Decoder/1');
add_line(model,'Decoder/1','Decoded Payload/1');
save_system(model,fullfile(folder,[model '.slx']));
end
