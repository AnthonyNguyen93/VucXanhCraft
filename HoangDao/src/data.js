import { DECORATIONS } from './projects.js';

// One tide is a full solar day. The clock pauses in menus.
export const DAY = 480, VERSION = 1, SAVE = 'hoang_dao_v1';
export const ITEMS = {
  pearl:['Ngọc trai',8],relic:['Mảnh sứ tàu cổ',15],kelp:['Rong biển',9],coral:['San hô trôi',1],
  wood:['Gỗ',0], stone:['Đá',1], fiber:['Sợi',2], rope:['Dây thừng',3],
  coco:['Dừa',4,8,24], fruit:['Quả rừng',5,12,4], fish:['Cá',6],
  meal:['Đồ nướng',7,34,0,6], water:['Nước',8,0,40], herb:['Lá thuốc',9,0,0,12],
  meat:['Thịt',10], cloth:['Vải',11], axe:['Rìu',12], rod:['Cần câu',13],
  ore:['Quặng đồng',14], bar:['Thỏi đồng',15], crop:['Rau củ',5,14,7],
  tonic:['Cao thuốc',9,0,0,55], stew:['Canh chua',7,55,28,16],
  sail:['Buồm',11], wire:['Dây đồng',15], gear:['Bánh răng',15], lens:['Thấu kính',8],
  oil:['Dầu đèn',9], seed:['Hạt',2],
};
export const BUILD = {
  home:['Mái trú',0,150,{wood:6,fiber:4},'Điểm trở về. Ngủ qua đêm và nâng cấp thành nhà sàn.'],
  fire:['Lửa trại',4,82,{wood:3,stone:4},'Nướng thịt, cá. Sưởi ấm để hồi máu vào ban đêm.'],
  bench:['Bàn mộc',5,113,{wood:9,stone:3,rope:1},'Mở dụng cụ, dệt vải và chế tạo các bộ phận máy.'],
  tank:['Bể hứng mưa',9,105,{wood:6,stone:5,rope:2},'Đựng 8 bình. Tự hứng nước nhanh hơn khi trời mưa.'],
  pier:['Bến thuyền',10,170,{wood:18,rope:4,cloth:1},'Đặt sát biển. Câu cá, đổi hàng và đi thuyền ra các hòn xa.', 'bay'],
  plot:['Vườn rau',8,122,{wood:7,stone:3,fiber:4},'Gieo hạt, tưới nước rồi thu hoạch. Có thể trồng nhiều luống.', 'mai'],
  kitchen:['Bếp đất',6,140,{wood:10,stone:12,cloth:2},'Nấu canh chua và sắc cao thuốc. Bếp rất cần trong mùa bão.', 'mai'],
  kiln:['Lò luyện',7,138,{stone:24,wood:10,rope:2},'Luyện quặng đồng và đúc bánh răng.', 'pick'],
  tower:['Chòi canh',14,126,{wood:22,rope:5,cloth:3,bar:2},'Bảo vệ trại trong bão. Mở đợt tuần tra trên đồi.', 'spear'],
  mill:['Cối xay gió',11,177,{wood:27,gear:3,cloth:5,rope:3},'Hứng gió phát điện. Tăng tốc sản xuất của dân làng.', 'kiln'],
  radio:['Máy vô tuyến',12,108,{wood:12,wire:4,gear:2,cloth:2},'Bắt tín hiệu và gọi đoàn thuyền.', 'mill'],
  cabin:['Nhà ngư dân',1,165,{wood:24,stone:12,rope:4,cloth:3},'Chỗ ở cho hàng xóm. Cải thiện sản lượng công việc.', 'mai'],
  store:['Kho tiếp tế',13,86,{wood:12,bar:1,rope:2},'Giữ đồ ăn khi kiệt sức. Nhận hàng cả xóm tại đây.', 'kiln'],
};
export const NO_LIMIT = ['plot','fire','tank','cabin'];
DECORATIONS.forEach(([name,frame,cost],i)=>{
  const key='decor'+i;
  BUILD[key]=[name,frame,frame===10?88:79,cost,'Trang trí cho làng. Di chuyển được sau khi đặt.',key];
  NO_LIMIT.push(key);
});
export const UPGRADES = [
  {wood:18,stone:9,rope:3,cloth:2}, {wood:35,stone:18,bar:6,cloth:5,gear:2},
];
export const HOUSES = ['Mái trú','Nhà lá','Nhà sàn'];
export const TOOLS = {
  mask:['Kính lặn',8,{fiber:4,stone:2},'Nhìn xa trong bóng nước và lặn xuống 16 m. Tự đeo khi xuống nước.','bench'],
  fins:['Chân vịt',11,{wood:3,rope:1},'Tăng tốc bơi 45%, hữu ích khi né cá mập.','bench'],
  air:['Bình dưỡng khí',8,{bar:2,rope:1,cloth:1},'Tăng dưỡng khí từ 45 lên 100 giây. Cùng kính lặn mở độ sâu 32 m.','kiln'],
  speargun:['Súng phóng lao',7,{bar:2,rope:1,wood:4},'Dưới nước tự ngắm mục tiêu. Bắn xa 9 m bằng F, thu dây sau mỗi phát.','kiln'],
  rings:['Nhẫn thủy triều',15,{pearl:2,bar:1},'Hai chiếc nhẫn ghép từ hai nửa một vỏ trai. Tìm ngọc ở Rạn Nguyệt.','bench'],
  cradle:['Nôi gỗ du',0,{wood:8,cloth:2,rope:1},'Lót vải mềm và treo quả chuông vỏ ốc bên nôi.','bench'],
  axe:['Rìu đá',12,{wood:3,stone:3,fiber:2},'Đốn cây lớn lấy gỗ và dừa.'],
  pick:['Cuốc chim',12,{wood:4,stone:6,rope:1},'Đập đá tảng và đào quặng ở sườn núi.', 'bench'],
  rod:['Cần câu',13,{wood:4,rope:2,stone:1},'Thả câu tại các bãi cá hoặc ở bến.', 'bench'],
  blade:['Dao phát',9,{wood:2,stone:2,fiber:3},'Chém vòng gần khi bị vây. Phát tre nhanh và thêm 3 sợi. Có thể làm bằng tay.'],
  spear:['Lao tre',3,{wood:7,stone:4,rope:2},'Đâm xa hơn dao. Canh lúc lợn rừng lấy đà để chặn cú lao và gây thêm 2 sát thương.', 'bench'],
  bow:['Cung săn',8,{wood:8,rope:3,cloth:1,stone:2},'Bắn từ xa. Hạ hươu trong một phát, kém hiệu quả với lợn rừng. Gồm tên dùng lại.', 'bench'],
  pack:['Túi nước',8,{cloth:3,rope:1,herb:2},'Giảm một phần ba lượng nước tiêu hao.', 'bench'],
  boots:['Giày rừng',11,{cloth:3,rope:2,bar:1},'Đi nhanh hơn, tốn ít sức khi chạy.', 'bench'],
  bronze:['Rìu đồng',12,{bar:4,wood:6,rope:2},'Chẻ gỗ nhanh hơn, mỗi thân cây thêm 3 gỗ.', 'kiln'],
  drill:['Cuốc đồng',12,{bar:4,wood:5,rope:2},'Khai khoáng nhanh hơn, thêm 2 quặng và 4 đá.', 'kiln'],
  hook:['Lưỡi câu',13,{bar:2,wire:1},'Vùng kéo rộng hơn và thêm 1 cá mỗi mẻ.', 'kiln'],
  coat:['Áo đi mưa',11,{cloth:5,rope:2,oil:1},'Chống lạnh khi mưa, giảm sát thương từ thú.', 'bench'],
  harpoon:['Đinh ba đồng',7,{bar:5,rope:2,wood:7},'Chặn thú đang lao, đâm xuyên lớp da dày. Gây thêm 1 sát thương lên lợn rừng.', 'kiln'],
};
export const WEAPONS={
  blade:{rank:1,reach:110,damage:2,cool:.48,energy:5,row:3,use:'Chém rộng · Phát tre'},
  spear:{rank:2,reach:154,damage:3,cool:.64,energy:7,row:0,use:'Chặn đà lợn rừng'},
  bow:{rank:2,reach:405,damage:4,cool:1.08,energy:12,row:2,use:'Săn hươu từ xa'},
  harpoon:{rank:3,reach:185,damage:5,cool:.79,energy:11,row:1,use:'Xuyên giáp · Chặn thú'},
};
export const TOOL_ART={mask:10,fins:11,air:12,speargun:7,rings:6,cradle:0,axe:0,pick:1,rod:2,spear:3,bronze:4,drill:5,hook:6,harpoon:7,bow:8,blade:9,pack:10,boots:11,coat:12};
export const TOOL_RANK={axe:1,pick:1,rod:1,bronze:2,drill:2,hook:2};
// Station access is unlocked settlement-wide after construction.
export const RECIPES = {
  rope:['Bện dây','rope',1,{fiber:3}],
  cloth:['Dệt vải','cloth',1,{fiber:4},'bench'],
  roast:['Nướng cá','meal',1,{fish:1,wood:1},'fire'],
  grill:['Nướng thịt','meal',1,{meat:1,wood:1},'fire'],
  stew:['Nấu canh chua','stew',2,{crop:2,fish:1,water:1,wood:1},'kitchen'],
  tonic:['Sắc cao','tonic',2,{herb:3,water:1},'kitchen'],
  oil:['Ép dầu dừa','oil',1,{coco:2,herb:1},'kitchen'],
  seed:['Tách hạt','seed',2,{fruit:1}],
  bar:['Luyện đồng','bar',1,{ore:2,wood:2},'kiln'],
  gear:['Đúc bánh răng','gear',1,{bar:2,stone:2},'kiln'],
  wire:['Kéo dây','wire',2,{bar:1,fiber:2},'bench'],
  sail:['May buồm','sail',1,{cloth:4,rope:3},'bench'],
  lens:['Mài kính','lens',1,{stone:10,oil:2,bar:1},'kiln'],
};
export const JOBS = {
  bay:[['Thả lưới',{fish:2}],['Gom củi',{wood:5}],['Đào đá',{stone:4,ore:1}]],
  mai:[['Ươm giống',{crop:2,seed:1}],['Tước sợi',{fiber:6}],['Hái thuốc',{herb:2,coco:1}]],
};
export const DEALS = [
  [{crop:4},{fiber:10}], [{fish:3},{wood:10}], [{meal:3},{ore:4}], [{cloth:2},{coco:4,herb:2}], [{stone:8},{seed:3,water:2}],
];
export const NOTES = [
  'Ngày 3 tháng 6. An, nếu con đọc được mấy dòng này, con đã tìm đúng bãi mẹ cập bến lần đầu. Lúc đó con bé bằng quả dừa.',
  'Bảy thích khoe chuyện kéo lưới bằng tay không. Hỏi lão về vết sẹo ở ngón cái xem. Lão cứu cả hai mẹ con mình đấy.',
  'Hôm nay con bé Mai gói mười hạt bí vào lá chuối. Nó bảo sẽ đem trồng trên mái nhà để khỏi sợ ngập.',
  'Sườn đá có những vệt xanh. Ông ngoại con gọi đấy là mạch máu của ngọn đèn. Đồng từ đây chạy tới tận đỉnh tháp.',
  'Người giữ đèn phải học thuộc nhịp của từng thuyền. Ba tiếng còi dài là tàu Phù Sa. Con nhớ chưa?',
  'Có một vạch chì ngang cửa sổ trạm gác. Mỗi năm con thêm một vạch. Lâu rồi vạch vẫn ở đó, chỉ có biển là cao lên.',
  'Đêm gió chướng. Mẹ đổi tuyến phao sang phía đông. Đừng tin luồng cũ trên tấm hải đồ màu lam.',
  'Họ bảo tắt đèn, chuyển cả xóm đi. Mẹ nghĩ về những chiếc thuyền chưa có vô tuyến. Ai sẽ đón họ trong đêm?',
  'Mai đã cất hạt trong chum. Bảy nhận chở đội cuối. Mẹ sẽ chạy ra Hòn Mắt kiểm tra rơ-le một lần nữa.',
  'Muối ăn hết tiếp điểm. Mẹ tháo lõi đèn mang lên thuyền cứu nạn. Trên thuyền có 23 người, có cả một em bé.',
  'Máy phát chỉ còn một lần gọi. Mẹ chọn phát tọa độ bãi tránh gió thay vì tên mình. Hy vọng con hiểu.',
  'Biển nuôi mình nhưng không giữ chân ai, An à. Ở lại hay ra đi, con cứ tự chọn. Nhớ để đèn sáng cho người về.',
];

// A milestone is [counter, quantity, instruction, optional map target].
// Delivery and receiver data belong to a chapter, so earlier deliveries cannot skip later scenes.
export const STORY = [
  {
    name:'Dạt vào Bãi Trăng', voice:'An',
    text:'Con tàu vỡ ngay trước mũi đá. Mình đã theo tín hiệu của mẹ suốt ba đêm, vậy mà trên đảo chẳng còn một ánh đèn. Mình phải nhặt túi đồ ở xác tàu. Bác Bảy biết đường ra biển, nếu còn ở đảo bác sẽ giúp mình đóng thuyền.',
    goals:[['wreck',1,'Lục xác tàu bên bờ biển','wreck'],['axe',1,'Nhặt cành, đá, sợi rồi chế rìu (C)'],['home',1,'Dựng mái trú trên đất trống (B)'],['fire',1,'Nhóm lửa trại (B)']],
    end:'Trong túi đồ có một mảnh hải đồ của mẹ. Ở bìa rừng phía tây, một cột khói mảnh vắt ngang những tán cây.',
  },{
    name:'Người vá lưới', voice:'An',
    text:'Có tiếng ai đập mái chèo vào đá. Mình nên mang ít nước và trái cây đến. Có thể người đó đã thấy mẹ trên đường rời đảo.',
    goals:[['spring',1,'Lấy nước ở suối Lưng Đồi','spring'],['bench',1,'Dựng bàn mộc'],['bay',1,'Tiếp tế cho bác Bảy','bay'],['rod',1,'Chế cần câu']],
    receiver:'bay', cost:{water:2,fruit:4,rope:2},
    reply:{voice:'Bảy',title:'Lời hẹn với bác Bảy',
      text:'Đủ dây vá lưới rồi! Bác về xóm chuẩn bị thuyền. Cháu làm cần câu ở mục Chế tạo, rồi về mái trú ngủ. Sáng mai ta ra bờ cát.',
      journal:'Bác Bảy đã nhận đồ tiếp tế. Sáng mai bác sẽ giúp mình đóng bến ở bờ cát.'},
    end:'“Mẹ cháu là người đóng cửa trạm đèn cuối cùng. Bác còn nợ bà ấy một chuyến đò.” Bảy mang lưới về trại. “Sáng mai, cháu ra bờ cát, bác sẽ chỉ cách đóng bến.”',
  },{
    name:'Con nước bạc', voice:'Bảy',
    text:'Trên hòn phía đông vẫn có người. Đóng bến trên cát sát biển. Câu 5 mẻ, nướng 4 phần cá rồi may buồm và đem nước đến bến. Cháu cứ kéo câu lúc phao vào vạch vàng. Bác lo phần lưới.',
    goals:[['pier',1,'Đóng bến sát bờ biển'],['catch',5,'Kéo trúng 5 mẻ cá','shoal'],['make:roast',4,'Nướng 4 phần cá'],['boat',1,'Lắp buồm và chất lương ở bến','pier']],
    receiver:'pier', cost:{sail:1,meal:4,water:3}, flag:'boat',
    end:'Bảy chỉ về những vệt nước màu hổ phách. “Qua dải này là Hòn Mầm. Khi nào về, cứ tìm con thuyền ở mé tây.”',
  },{
    name:'Chum hạt giống', voice:'Bảy',
    text:'Mai đang cứu vườn giống ở giữa Hòn Mầm. Cháu mang 4 lá thuốc, 2 vải và 3 dừa đến cho cô ấy. Thiếu vải thì hái bông trên đảo để dệt. Nhớ chế lao tre phòng thân.',
    goals:[['mai',1,'Vượt biển và đón Mai','mai'],['spear',1,'Chế lao tre ở bàn mộc'],['tank',1,'Đặt bể hứng nước'],['plot',2,'Lập hai luống rau'],['shell',1,'Lặn tìm vỏ ốc của mẹ ở bãi cạn']],
    receiver:'mai',cost:{herb:4,cloth:2,coco:3},
    reply:{voice:'Mai',title:'Mai và chum hạt giống',
      text:'Vải này vừa đủ bọc chum hạt. Chị giữ lấy năm hạt giống và ba bình nước nhé. Em về xóm trước, chị ra thuyền ở bờ tây rồi về cùng trồng rau!',
      journal:'Mai đã nhận đủ đồ. Cô ấy gửi mình năm hạt giống và ba bình nước để cùng gây lại vườn rau ở xóm.'},
    end:'Vỏ ốc có ba vạch chì giống dấu trên cuốn sổ của mẹ. Giữa hai trang giấy ướt là một tấm vé tàu Phù Sa.',
  },{
    name:'Bữa cơm ba người', voice:'Mai',
    text:'Mẹ chị gửi em giữ hạt bí này. Chị tưới từng luống nhé, em sẽ gom thêm thức ăn. Mình nấu nồi canh đầu tiên mừng ngày về.',
    goals:[['harvest',4,'Thu hoạch 4 lượt tại vườn','plot'],['kitchen',1,'Xây bếp đất'],['make:stew',4,'Nấu 4 phần canh chua'],['level',1,'Nâng mái trú thành nhà lá','home'],['mask',1,'Mài kính lặn'],['fins',1,'Ghép chân vịt']],
    end:'Nét chì hiện lên trên trang giấy khô. Đèn biển cạn dầu. Cuộn dây dẫn đã bị tháo và mang vào tận mỏ đồng.',
  },{
    name:'Mạch đồng đỏ', voice:'An',
    text:'Phải có đồng mới làm lại được máy phát. Vách Đỏ ở phía tây bắc vẫn còn đường mòn. Cuốc chim sẽ giúp mình mở lối.',
    goals:[['pick',1,'Chế cuốc chim'],['mine',6,'Khai thác 6 vỉa quặng','mine'],['kiln',1,'Xây lò luyện'],['make:bar',10,'Đúc 10 thỏi đồng'],['drill',1,'Lắp cuốc đồng'],['air',1,'Chế bình dưỡng khí'],['speargun',1,'Ráp súng phóng lao']],
    end:'Dưới chân lò là mảnh biển số tàu Phù Sa. Thuyền của đội sơ tán vẫn chưa ra khỏi vùng biển này.',
  },{
    name:'Lối mòn bị xới', voice:'Mai',
    text:'Báo Gai đã dồn đàn lợn về sát xóm. Em sẽ giữ lối sau chòi. Cần trữ thuốc và dựng chòi để nhìn thấy chúng từ xa.',
    goals:[['make:tonic',4,'Sắc 4 phần cao thuốc'],['boar',3,'Săn 3 lợn rừng ở vùng đồi (F)','hill'],['tower',1,'Dựng chòi canh'],['watch',1,'Tiếp tế cho chòi gác','tower'],['panther',1,'Đẩy lùi Báo Gai ở Đồi Gió','hill']],
    receiver:'tower',cost:{meal:5,tonic:2,water:4},flag:'watch',
    end:'Báo Gai rút vào rừng sâu. Từ chòi cao, An nhìn thấy một mảnh vải đỏ trên nóc trạm khí tượng. Có người cố ra hiệu.',
  },{
    name:'Cánh quạt ngược gió', voice:'Bảy',
    text:'Trạm trên đỉnh Đồi Gió có bản vẽ cánh quạt. Đồng hồ kẹt, nhớ đọc mấy con số người trực để lại. Đủ gió rồi thì thử phát điện.',
    goals:[['wind',1,'Giải mã cửa trạm Đồi Gió','hill'],['bronze',1,'Rèn rìu đồng'],['mill',1,'Dựng cối xay gió'],['store',1,'Lập kho tiếp tế']],
    end:'Máy phát chạy. Trong tiếng gió rít, Mai nhận ra tiếng lạch cạch của một đài phát tín hiệu ngoài khơi.',
  },{
    name:'Ba tiếng còi', voice:'An',
    text:'Tàu Phù Sa gọi bằng ba hồi còi. Mẹ vẫn dặn mình phải nghe đủ ba tiếng mới trả lời. Máy thu sẽ dẫn đến hộp tín hiệu mẹ buộc trên xác một chiếc tàu kéo. Mình cần thả neo, lặn xuống đó.',
    goals:[['radio',1,'Lắp máy vô tuyến'],['tune',1,'Dò kênh Phù Sa ở máy vô tuyến','radio'],['wreckLog',1,'Tìm hộp tín hiệu dưới xác tàu'],['cabin',1,'Dựng nhà ngư dân'],['aid',1,'Gửi gói tiếp tế qua bến','pier']],
    receiver:'pier',cost:{stew:6,tonic:3,cloth:4},flag:'aid',
    end:'“Phù Sa gọi đảo. Chúng tôi có 23 người. Người giữ đèn đang ở đây. Chúng tôi không thấy luồng vào.”',
  },{
    name:'Mắt biển', voice:'Mai',
    text:'Hải đăng nằm trên Hòn Mắt. Em thấy bốn vạch khắc bên dưới chân đèn, giống dấu mẹ chị vẽ quanh miệng chum hạt.',
    goals:[['gate',1,'Đi Hòn Mắt, mở cửa tháp','light'],['make:lens',3,'Mài 3 thấu kính'],['glass',1,'Lắp kính lên đỉnh tháp','light']],
    receiver:'light',cost:{lens:3,wire:6,gear:2},flag:'glass',
    end:'Từ ban công tháp, An thấy bốn vệt sóng đập vào đá ngầm. Tấm hải đồ cũ vẽ sai cả tuyến vào.',
  },{
    name:'Dấu phao trôi', voice:'Bảy',
    text:'Bão đã xô phao dạt ra ba nơi. Bác ghi vị trí cuối của chúng. Tìm lại từng cái, chuẩn bị dây và phao nổi, bác sẽ đi thả.',
    goals:[['buoy0',1,'Tìm phao dưới rừng tre','buoy0'],['buoy1',1,'Lấy phao Hòn Mầm','buoy1'],['buoy2',1,'Lấy phao Hòn Mắt','buoy2'],['route',1,'Đưa phao cho bác Bảy','bay']],
    receiver:'bay',cost:{rope:9,cloth:4,oil:4},flag:'route',
    end:'Luồng mới đi vòng qua mũi đông. Tàu sẽ cần một đêm lặng gió. Nhưng mây đen đã chạm đỉnh đồi.',
  },{
    name:'Tâm bão', voice:'Mai',
    text:'Mọi người sẽ trú trong nhà sàn. Mình gia cố nhà, kiểm tra từng công trình sau cơn gió và cất lương khô lên kệ cao.',
    goals:[['level',2,'Nâng nhà lá thành nhà sàn','home'],['coat',1,'May áo đi mưa'],['repair',3,'Sửa 3 công trình hư sau bão'],['safe',1,'Cất lương khô vào kho','store']],
    receiver:'store',cost:{meal:8,crop:10,water:6},flag:'safe',
    end:'Bão qua, nhà vẫn đứng. Rạng sáng có giọng nói quen thuộc vọng ra từ chiếc đài. “An, con nghe thấy mẹ không?”',
  },{
    name:'Tọa độ của mẹ', voice:'Mẹ',
    text:'Mẹ tháo lõi đèn làm nguồn cho tàu cứu nạn. Bây giờ mẹ đọc cho con cách quấn lại. Con lấy cuộn dự phòng ở Đồi Gió. Nhật trình mẹ cất trong hang dưới chân vách đá. Cẩn thận con mực canh cửa hang!',
    goals:[['coil',1,'Tìm lõi dự phòng ở Đồi Gió','hill'],['abyss',1,'Lấy nhật trình của mẹ trong hang Mực Đèn'],['make:wire',18,'Kéo đủ 18 sợi dây đồng'],['power',1,'Đấu điện từ cối xay','mill'],['cabin',2,'Cất nhà ngư dân thứ hai']],
    receiver:'mill',cost:{wire:8,bar:5,gear:3,rope:4},flag:'power',
    end:'Hai vệt sáng chớp trên biển. Phù Sa đã trông thấy điện ở xóm. Chỉ còn ngọn đèn trên tháp vẫn tắt.',
  },{
    name:'Bếp lửa đón tàu', voice:'Mai',
    text:'Nếu cả tàu lên bờ, từng ấy người phải có nước và bữa nóng. Mình gieo thêm rau, gom thức ăn rồi đưa ra bến.',
    goals:[['plot',4,'Mở rộng lên 4 luống rau'],['harvest',12,'Thu hoạch tổng cộng 12 lượt'],['catch',14,'Đạt 14 mẻ câu thành công','shoal'],['feast',1,'Giao bữa ăn ra bến','pier']],
    receiver:'pier',cost:{stew:12,meal:8,water:8,tonic:4},flag:'feast',
    end:'Tiếng bát đĩa lan trên bãi. Bên kia vịnh, chiếc tàu từ từ thả neo, chờ một ánh sáng.',
  },{
    name:'Ánh đèn cuối vịnh', voice:'An',
    text:'Mẹ từng giữ ngọn đèn một mình. Hôm nay cả xóm cùng đốt nó. Phải mang dầu, dây và bánh răng ra tháp, rồi chọn đường về cho mình.',
    goals:[['fuel',1,'Mang nhiên liệu đến Hòn Mắt','light'],['ending',1,'Thắp đèn và chọn hướng đi','light']],
    receiver:'light',cost:{oil:8,wire:6,gear:3,cloth:4},flag:'fuel',
    end:'Đèn bừng sáng. Hai mươi ba người theo những chiếc phao đỏ vào bến. Mẹ bước xuống cuối cùng, tay ôm chiếc la bàn cũ của An.',
  },
  {
    name:'Những người trở về',voice:'Mẹ',
    text:'Con nhớ vỏ ốc mẹ buộc lên mũi thuyền chứ? Đặt nó cạnh hộp tín hiệu và nhật trình. Ba kỷ vật sẽ cho con biết vì sao mẹ quay lại đây.',
    goals:[['shell',1,'Nhặt vỏ ốc ba vạch'],['panther',1,'Giữ lối lên đồi'],['wreckLog',1,'Tìm hộp tín hiệu'],['abyss',1,'Tìm nhật trình'],['album',1,'Ghép kỷ vật với mẹ ở nhà','home'],['date',1,'Nhận lời hẹn ở bến','pier']],
    end:'Lần đầu sau nhiều tháng, An vẽ lên hải đồ một nơi mình muốn đến, thay vì một nơi có người cần cứu.',
  },{
    name:'Hai người trồng một khu vườn',voice:'An',
    text:'Một mùa gió đã qua. Chúng mình thay nhau trực đèn. Hôm nay đến lượt mình chuẩn bị bữa tối và giữ lời hứa trồng một cây trước hiên.',
    goals:[['gardenDate',1,'Trồng cây bên vườn','plot'],['irrigate',1,'Nối mương tưới cây bên vườn','plot'],['picnic',1,'Mang hai phần canh đến suối','spring'],['duet',1,'Đáp lại tiếng chuông ở nhà','home']],
    end:'Hai chiếc võng treo cạnh nhau dưới hiên. Tiếng chuông ấy từ nay là lời hẹn về nhà.',
  },{
    name:'Trăng nằm trong vỏ trai',voice:'Bảy',
    text:'Muốn tìm ngọc làm nhẫn, đi Rạn Nguyệt. Mặt trăng lên, vỏ trai mở. Nhưng nhớ hỏi người ta có muốn cùng cháu đi đến già không đã!',
    goals:[['promise',1,'Nói chuyện tương lai ở nhà','home'],['moon',1,'Lặn đến hai vỏ trai ở Rạn Nguyệt'],['rings',1,'Chế nhẫn thủy triều'],['proposal',1,'Hẹn nhau trên hải đăng','light']],
    end:'Hai người cùng nói “đồng ý”, rồi bật cười vì mỗi người đã chuẩn bị một lời cầu hôn riêng.',
  },{
    name:'Lễ cưới mùa gió nam',voice:'Mẹ',
    text:'Mẹ đã lấy bộ bát sơn mài xuống. Hai đứa chọn nơi làm lễ, nhờ bác Bảy dẫn cả xóm tới. Mẹ sẽ thắp ngọn đèn đầu tiên.',
    goals:[['venue',1,'Chọn nơi cưới với bác Bảy','bay'],['feastDay',1,'Bày tiệc ở bếp đất','kitchen'],['wedding',1,'Trao nhẫn và đọc lời thề']],
    end:'Đêm ấy cả vịnh treo đèn. Đôi vợ chồng mới cưới cùng chèo về mái nhà trên Đảo Trăng.',
  },{
    name:'Vạch chì đầu tiên',voice:'An',
    text:'Một năm sau lễ cưới, chúng mình sắp đón một em bé. Mẹ gửi lại cái thước gỗ từng đo chiều cao của mình. Trên thước vẫn còn nét chì nhòe muối.',
    goals:[['cradle',1,'Đóng nôi gỗ'],['lullaby',1,'Tập bài ru ba tiếng chuông ở bến','pier'],['child',1,'Về nhà đón con và đặt tên','home']],
    end:'Mặt trời lên. Trên khung cửa có thêm một vạch chì bé xíu. Từ biển nhìn vào, ba ô cửa sổ sáng như ba ngôi sao.',
  },
];
export const PUZZLES = {
  wind:['Cửa trạm gió','“Gió đông thổi bảy lần, gió nam ba lần, gió tây hai lần.” Nhập số lần theo thứ tự Tây, Đông, Nam.', '273'],
  tune:['Kênh Phù Sa','Ba hồi còi, ngắt một nhịp, rồi thêm hai hồi. Tần số gồm số hồi đầu, số nhịp nghỉ và số hồi cuối.', '312'],
  gate:['Chốt đèn biển','Bốn bánh răng ghi 1, 2, 4, 8. Khóa quay từ số lớn về số nhỏ.','8421'],
  coil:['Cuộn dự phòng','Trên lõi có khắc dãy 2, 4, 6. Nhập hai số chẵn kế tiếp, viết liền nhau.','810'],
};
export const CONTRACTS = [
  ['Bó lưới mới','bay',{rope:5,cloth:1},{fish:6,herb:3}],
  ['Vườn dược liệu','mai',{herb:7,seed:4},{oil:3,fruit:5}],
  ['Mồi ngoài khơi','bay',{meat:3,coco:2},{ore:8,stone:5}],
  ['Dệt rèm','mai',{cloth:5,fruit:3},{tonic:5,seed:8}],
  ['Ghép thuyền','bay',{wood:18,bar:3},{gear:3,water:4}],
  ['Vườn ươm','mai',{crop:12,water:6},{cloth:6,rope:5}],
  ['Chuyến lưới đêm','bay',{oil:5,meal:6},{wire:8,lens:1}],
  ['Bàn tiệc nhỏ','mai',{stew:8,fruit:5},{bar:8,herb:6}],
];
