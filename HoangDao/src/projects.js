// Regional works remain available after the story. Each repaired place is
// visible in the world and unlocks an extra decoration for the settlement.
export const WORKS=[
  ['Bãi ươm',1860,3290,8,'Mai','Trồng lại hàng dừa chắn cát. Lấy dừa làm giống, cành làm cọc và bện sợi.',{coco:6,wood:12,rope:3},'coco'],
  ['Vạt thuốc ven suối',2040,2810,14,'Mai','Dựng giàn đất cho cây thuốc khỏi bị dòng lũ cuốn đi.',{herb:12,fiber:14,stone:12},'herb'],
  ['Sân phơi cá',823,2690,13,'Bảy','Đan vỉ tre, đóng giàn rồi phơi mẻ cá đầu mùa cho cả xóm.',{fish:12,wood:18,rope:5},'fish'],
  ['Hàng rào rừng tre',1240,1970,10,'Mai','Đường sang bãi lưới có dấu thú. Chắn lối để chúng không dẫm lên luống non.',{wood:28,crop:12,rope:8},'fiber'],
  ['Giếng ngọt Hòn Mầm',5090,3590,11,'Mai','Lót đá xuống mạch nước và đun cao thuốc sát trùng cho người đi biển.',{stone:25,water:8,tonic:4},'water'],
  ['Kho mỏ',1250,1040,12,'Bảy','Gia cố vách hầm, đóng giá để cuốc và làm ròng rọc kéo đá.',{wood:24,gear:3,bar:6},'ore'],
  ['Đèn đồi phía bắc',2170,735,15,'An','Đốt đèn dẫn lối cho người đi tuần tra. Mang theo thuốc phòng khi gặp thú.',{oil:5,cloth:6,tonic:4},'oil'],
  ['Cột gió sườn đông',3520,1440,9,'An','Dựng cờ chỉ gió cho những thuyền khuất sau Hòn Mắt.',{cloth:7,wire:8,rope:6},'cloth'],
  ['Giếng trên đồi',3010,1640,11,'Mai','Làm máng hứng nước ngọt cho những chuyến đi dài lên trạm gác.',{stone:30,bar:8,gear:3},'water'],
  ['Vườn tháp đèn',4880,670,8,'Mẹ','Trồng những cây đầu tiên cho vườn rau của người giữ đèn.',{crop:20,water:9,seed:12},'crop'],
  ['Bến khô Hòn Mắt',5050,1420,13,'Bảy','Phơi cá, trữ bữa nóng cho người trông phao tuyến đông.',{meal:12,stew:8,rope:7},'meal'],
  ['Kè chắn sóng',3750,2360,10,'Bảy','Đóng cọc, buộc dây đồng giữ kè trước đợt gió chướng.',{stone:40,wood:45,wire:12},'stone'],
  ['Bếp thuốc Hòn Mầm',4750,3000,14,'Mai','Lập trạm thuốc để tàu qua vịnh có chỗ ghé khi gặp nạn.',{herb:15,tonic:8,cloth:6},'tonic'],
  ['Chợ phiên',1860,2000,12,'Mai','Chuyển nông sản và vật liệu lên phiên chợ ở ngã ba đường rừng.',{fruit:18,crop:18,fish:15,gear:4},'gear'],
  ['Đường đèn về xóm',3340,3170,15,'Mẹ','Đón tàu bằng dãy đèn treo. Ngọn hải đăng soi lối ngoài biển, còn đây là đèn trên bờ.',{lens:4,oil:8,cloth:12,wire:8},'bar'],
];
export const DECORATIONS=[
  ['Dừa non',8,{coco:1,wood:1}],['Cờ gió',9,{cloth:2,wood:3}],['Rào hoa',10,{wood:4,fiber:3}],
  ['Đài nước',11,{stone:12,bar:2}],['Giá củi',12,{wood:5}],['Giàn phơi',13,{fish:2,wood:4}],
  ['Vườn thuốc',14,{herb:3,stone:4}],['Đèn lồng',15,{oil:1,cloth:2,wood:3}],
];
export function workSites(){
  return WORKS.map(([name,x,y],i)=>({id:'work'+i,kind:'site',name,x,y,sheet:'s',frame:9,size:84,index:i}));
}
export function builtHere(g,i){return Number.isFinite(g.s.projects[i]);}
export function finishWork(g,o) {
  if(!g.closeTo(o)||!o.id.startsWith('work')||!g.visible(o))return false;
  const i=o.index,[,,,frame,,,cost,goods]=WORKS[i];
  if(builtHere(g,i)){
    if(g.s.time<g.s.projects[i])return g.say('Địa điểm đang chuẩn bị hàng.');
    g.give({[goods]:goods==='water'?6:3});g.s.projects[i]=g.s.time+360;
  }else{
    if(!g.pay(cost))return false;
    g.s.projects[i]=g.s.time;
    o.frame=frame;o.size=118;
    g.emit('sound','build');g.say('Đã khôi phục '+o.name+'. Mở trang trí trong Xây dựng.');
  }
  g.emit('save');return true;
}
