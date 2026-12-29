const paths={
  play:'M7 4l13 8-13 8z',
  compass:'M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0M16.8 7.2l-3.1 6.5-6.5 3.1 3.1-6.5z',
  bag:'M5 20V9a7 7 0 0 1 14 0v11q0 2-2 2H7q-2 0-2-2M5 13H2v6h3m14-6h3v6h-3M8 21v-6q0-2 2-2h4q2 0 2 2v6M10 7h4',
  map:'M3 5l6-3 6 3 6-3v17l-6 3-6-3-6 3zM9 2v17m6-14v17',
  book:'M12 6Q9 3 2 4v16q7-1 10 2 3-3 10-2V4q-7-1-10 2v16',
  build:'M2 11l10-9 10 9M5 9v12h14V9m-10 12v-8h6v8',
  craft:'M3 19 14 8m3 3L6 22H3v-3M9 4l5-2q2 0 4 2l4 4-5 5-6-6z',
  menu:'M3 5h18M3 12h18M3 19h18',
  audio:'M3 9h4l5-5v16l-5-5H3zM16 8q4 4 0 8m3-11q7 7 0 14',
  mute:'M3 9h4l5-5v16l-5-5H3zM16 9l6 6m-6 0 6-6',
  help:'M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0m-13-3a3 3 0 1 1 5 2l-2 2v1m0 3v.2',
  back:'M20 12H4l7-7m-7 7 7 7',close:'M5 5l14 14M19 5 5 19',
  check:'m4 12 5 5L20 6',add:'M12 4v16M4 12h16',save:'M5 3h12l4 4v14H3V3zM8 3v6h8V3M7 21v-7h10v7',
  heart:'M12 21 3 12C-3 3 8 0 12 7 16 0 27 3 21 12z',
  food:'M18 15a6 6 0 1 0-9-7l-1 5 3 3zM8 13 5 16q-4-1-3 3 0 2 2 1 0 3 3 2 2 0 1-3l3-3',
  drop:'M12 2Q5 11 5 15a7 7 0 1 0 14 0Q19 11 12 2M9 15q0 3 3 3',
  bolt:'M13 2 4 14h7l-1 8 10-12h-8z',
  sun:'M17 12a5 5 0 1 1-10 0 5 5 0 0 1 10 0M12 1v3m0 16v3M1 12h3m16 0h3M4 4l2 2m12 12 2 2m0-16-2 2M6 18l-2 2',
  moon:'M21 15A10 10 0 0 1 9 3a10 10 0 1 0 12 12',
  rain:'M6 15a4 4 0 1 1 0-8 6 6 0 0 1 12 1 4 4 0 0 1 0 8M8 15l-2 5m7-5-2 5m6-3-2 5',
  attack:'M6 14 17 3l5-1-1 5-11 11M4 12l8 8m-5-3-5 5',
  hand:'M5 12V7a1.5 1.5 0 0 1 3 0v4-7a1.5 1.5 0 0 1 3 0v7-8a1.5 1.5 0 0 1 3 0v8-5a1.5 1.5 0 0 1 3 0v8l3-3q3-1.5 2 2l-5 8q-3 2-8 0l-6-7q-2-4 2-2z',
  run:'M15 4a2 2 0 1 0 4 0 2 2 0 1 0-4 0M4 10l4-4 5 2 3 5h5m-8-5-4 6 5 2-1 6m-4-8-3 5H2',
  fullscreen:'M3 9V3h6m6 0h6v6m0 6v6h-6m-6 0H3v-6',
  scroll:'M4 9V5q0-2 2-2h13q2 0 2 2v14q0 2-2 2H6q-3 0-3-3v-2h14v2q0 3 2 3M8 7h8M8 11h6M6 3v13',
};
export const icon=k=>`<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.85" stroke-linejoin="round" stroke-linecap="round"><path d="${paths[k]}"/></svg>`;
export const btn=(act,label,k='',cls='',disabled=false)=>`<button data-do="${act}" class="${cls}" ${disabled?'disabled':''}>${k?icon(k):''}${label}</button>`;
export const circle=(act,label,k)=>`<button data-do="${act}" title="${label}" aria-label="${label}" class="circle">${icon(k)}</button>`;
export const art=(sheet,frame,size=44)=>`<i class="art ${sheet}" style="width:${size}px;height:${size}px;background-position:${frame%4*100/3}% ${Math.floor(frame/4)*100/3}%"></i>`;

// Distinct silhouettes for expedition and household equipment.
const gearPaths={
  mask:'M8 20Q12 15 32 20Q52 15 56 20L53 38Q47 48 36 40L32 32L27 40Q15 48 11 38ZM56 26H61V5H55V12H56Z M14 26L25 24 M39 26L47 24',
  fins:'M10 18Q6 3 18 5Q27 6 24 21L29 54L8 59ZM40 18Q33 6 45 4Q55 3 54 18L59 54L38 59Z M11 22L23 21M41 22L53 21M17 27L18 49M47 27L48 49',
  air:'M13 26Q13 14 20 14H27Q34 14 34 26V55H13ZM36 23Q46 11 53 24V55H36ZM23 14V6H45V18M17 6H28M13 31H53V38H13Z',
  speargun:'M7 45L47 12L51 17L10 53Z M21 39L31 50L27 55L15 44M31 28L43 30L45 24M13 35L55 4L53 11L61 14L51 18M10 40Q8 15 40 18',
  rings:'M33 35A14 14 0 1 1 5 35A14 14 0 1 1 33 35M59 33A16 16 0 1 1 27 33A16 16 0 1 1 59 33M33 13L38 6H47L52 13L43 22Z',
  cradle:'M5 30Q12 57 32 54Q52 57 59 30ZM6 26Q8 8 27 8V26ZM7 52Q31 66 57 52M20 35V43M31 35V48M43 35V43',
  pearl:'M31 54Q-3 33 6 23Q10 15 18 18Q21 7 31 14Q43 6 46 18Q58 11 58 25Q62 37 31 54ZM43 40A11 11 0 1 1 21 40A11 11 0 1 1 43 40M22 26L19 19M43 26L46 19',
  kelp:'M31 59Q4 45 12 25Q23 29 29 42Q17 16 35 4Q42 19 33 40Q42 22 54 22Q51 47 31 59Z',
  relic:'M14 6H45L39 17Q62 37 41 56H20Q-2 39 20 17ZM13 25H46M14 32H47M22 7L30 16L26 19L36 28',
  coral:'M30 57V8H35V27Q49 27 47 9H54Q57 35 35 35V57ZM29 46Q7 46 7 22H13Q13 39 29 39Z',
};
export function equipmentArt(key,size){
  const cool=['mask','fins','air','kelp','pearl'].includes(key);
  if(!gearPaths[key])return '';
  return `<svg viewBox="0 0 64 64" style="width:${size}px;height:${size}px" aria-hidden="true"><circle cx="32" cy="32" r="31" fill="#0b2934"/><path d="${gearPaths[key]}" fill="${cool?'#287a85':'#9d5235'}" stroke="${cool?'#92f5e3':'#ffcf7f'}" stroke-width="2.6" stroke-linejoin="round" stroke-linecap="round"/></svg>`;
}
