// Only a completed action advances the chapter. Closing a conversation or
// mistyping the bell pattern never charges supplies or consumes a choice.
export function beloved(g){return g.s.avatar==='man'?'Mai':'Khôi';}
export const homeEvents={
  album:{title:'Hải đồ của mẹ',line:'Ghép vỏ ốc với mảnh băng ở xác tàu. Nhật trình chỉ về đâu?',pattern:[0,2,1],clue:'Mẹ đặt vỏ ốc trước, nhật trình sau cùng. Hộp tín hiệu nằm giữa.',parts:['Vỏ ốc','Nhật trình','Hộp tín hiệu']},
  date:{title:'Một lời mời',line:'“Từ ngày về bờ, mình vẫn tự hỏi ngoài những con tàu, An thích vẽ gì? Mai mình cùng đi nhé?”',options:['Vẽ vịnh lúc bình minh','Ngắm sao trên bến']},
  gardenDate:{title:'Dưới mái hiên',line:'Hai người lấy hạt trong chum cũ, trồng một cây bàng cạnh luống rau. “Mười năm nữa, chỗ này sẽ có đủ bóng mát cho cả nhà.”',cost:{seed:1,water:1},options:['Cùng trồng cây']},
  irrigate:{title:'Mương dẫn nước',line:'Xoay các ống tre để nối dòng nước từ suối bên trái đến gốc cây dưới cùng bên phải. Đoạn đã có nước sẽ sáng màu xanh.',options:[]},
  picnic:{title:'Bữa tối bên suối',line:'“Hồi bão lớn, mình sợ nhất là quên mất mùi một bữa cơm nhà. An có muốn sau này mình cùng nấu mỗi tối không?”',cost:{stew:2},options:['Chia hai bát canh']},
  duet:{title:'Chuông gió ngoài hiên',line:'Hai người buộc ba vỏ ốc ngoài cửa. Gõ đáp lại tín hiệu hẹn nhau về nhà.',pattern:[2,0,1,0],clue:'Vỏ lớn gọi trước, vỏ bé trả lời. Vỏ vừa xen vào, bé đáp lần cuối.',parts:['Bé','Vừa','Lớn']},
  promise:{title:'Hẹn qua mùa bão',line:'“Mình muốn già đi bên An. Trước khi chọn nhẫn, ta hứa với nhau một điều được không?”',options:['Luôn cùng nhau ra khơi','Thay nhau giữ đèn']},
  proposal:{title:'Hai chiếc nhẫn',line:'An mở lòng bàn tay. Người bên cạnh cũng đang giấu một chiếc hộp. “Chúng mình làm một gia đình nhé?”',options:['Trao nhẫn dưới ngọn đèn','Trao nhẫn khi bình minh lên']},
  venue:{title:'Thiệp cưới của xóm',line:'Bác Bảy đã gọi đủ thuyền về. “Hai đứa muốn bác kết hoa ở đâu?”',options:['Bến thuyền','Hải đăng']},
  feastDay:{title:'Mâm cơm sum họp',line:'Mẹ bày bát. Bác Bảy nhóm lửa. Cả xóm cùng gói những phần cá nướng trong lá chuối.',cost:{meal:3,crop:2,water:2},options:['Dọn tiệc mời xóm chài']},
  wedding:{title:'Ngày thành hôn',line:'Hai người nắm tay trước gia đình và cả xóm. “Trước biển và những người thân yêu, mình nguyện cùng An chăm sóc mái nhà này.”',options:['Dẫu bão cũng về bên nhau','Cùng nhau đi trọn đời']},
  lullaby:{title:'Lời ru của biển',line:'Mấy tháng sau, mẹ mang chuông xuống bến. “Con nhớ tiếng gọi của tàu Phù Sa không? Thử gõ thật khẽ cho bé nghe.”',pattern:[1,1,1,0,2,2],clue:'Ba tiếng sóng, một tiếng gió, hai tiếng mưa.',parts:['Gió','Sóng','Mưa']},
  child:{title:'Chào con đến với đảo',line:'Ngày đầu mùa nắng, em bé chào đời. Hai vợ chồng đặt con vào chiếc nôi gỗ. Ngoài hiên, bà đã mài sẵn bút chì.',options:['Bình An','Hải Đăng','Minh Châu','An Nhiên']},
};
export function familySite(g,key){
  const id=key==='wedding'?(g.s.family.venue==='Hải đăng'?'light':'pier'):g.goal?.[3];
  return g.building(id)||g.site(id);
}
export function atEvent(g,key){
  const event=homeEvents[key];
  return key===g.goal?.[0]&&!!event&&!g.s.voyage&&!g.s.explore&&g.closeTo(familySite(g,key))&&(!event.cost||g.can(event.cost));
}
export function chooseLife(g,key,choice){
  if(!atEvent(g,key)||!Number.isInteger(choice))return false;
  const event=homeEvents[key],f=g.s.family;
  if(key==='irrigate')return turnPipe(g,choice);
  if(event.pattern){
    g.chimes??=[];
    if(choice!==event.pattern[g.chimes.length]){
      g.chimes=[];return g.say('Chưa khớp. Thử từ đầu theo dòng gợi ý.');
    }
    g.chimes.push(choice);g.emit('sound','craft');
    if(g.chimes.length!==event.pattern.length)return false;
    g.chimes=[];
  }else if(!event.options[choice])return false;
  if(event.cost&&!g.pay(event.cost))return false;
  const field=({date:'date',venue:'venue',promise:'vow',proposal:'proposal',child:'baby'})[key];
  if(field)f[field]=event.options[choice];
  g.bump(key);g.emit('sound','build');g.checkStory();g.emit('save');return true;
}

// Corner and straight tiles connect the spring at the left to the tree at
// the right. Follow the real connections to highlight the first loose joint.
const pipes=[[3,1],[3,1],[3,2],[1,2],[1,3],[0,3],[0,1],[3,1],[3,1]];
const startTurns=[1,0,3,2,1,0,3,0,1];
export function gardenFlow(g){
  const turns=g.pipes||startTurns,wet=new Set();
  const ends=pipes.map((pair,i)=>pair.map(n=>(n+turns[i])%4));
  let i=0,inlet=3;
  while(i>=0&&i<9&&!wet.has(i)){
    if(!ends[i].includes(inlet))break;
    wet.add(i);
    const out=ends[i].find(e=>e!==inlet);
    if(i===8&&out===1)return {ends,wet,solved:true};
    if((i%3===0&&out===3)||(i%3===2&&out===1))break;
    i+=[-3,1,3,-1][out];inlet=(out+2)%4;
  }
  return {ends,wet,solved:false};
}
export function turnPipe(g,i){
  if(!atEvent(g,'irrigate')||!Number.isInteger(i)||i<0||i>=9)return false;
  g.pipes??=startTurns.slice();
  g.pipes[i]=(g.pipes[i]+1)%4;g.emit('sound','drink');
  if(!gardenFlow(g).solved)return false;
  g.bump('irrigate');g.give({crop:4,fruit:3});g.emit('save');g.checkStory();return true;
}
