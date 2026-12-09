export class ApiError extends Error{constructor(status,code,message,details=[]){super(message);Object.assign(this,{status,code,details});}}
export const invalid=(details)=>new ApiError(400,'VALIDATION_ERROR','Please correct the submitted values.',details);
export const missing=()=>new ApiError(404,'NOT_FOUND','Record not found.');
export const duplicate=()=>new ApiError(409,'DUPLICATE_RECORD','This sleep session already exists.');
