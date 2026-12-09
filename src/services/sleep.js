import {validateLog,weekly,dateKey,monday,shift,duration} from '../utils/sleep.js';import {invalid} from '../utils/errors.js';
export function normalized(l,now){const e=validateLog(l,now);if(e.length)throw invalid(e);return {bed_at:new Date(l.bed_at).toISOString(),wake_at:new Date(l.wake_at).toISOString(),quality:l.quality,note:l.note};}
export function record(l){return {...l,bed_at:new Date(l.bed_at).toISOString(),wake_at:new Date(l.wake_at).toISOString(),note:l.note??'',duration_minutes:duration(l.bed_at,l.wake_at)};}
export async function trends(repo,week,now){const p=await repo.preferences();const w=week??monday(dateKey(now,p.timezone));return weekly(await repo.all({from:w,to:shift(w,6)},p),p,w);}
