const u = (id: string, w = 1200) =>
  `https://images.unsplash.com/${id}?w=${w}&q=75&auto=format&fit=crop`;

export const images = {
  lagos: u("photo-1618828665011-0abd973f7bb8", 1600),
  doctorPortrait: u("photo-1651008376811-b90baee60c1f", 900),
  doctorVideo: u("photo-1651008376811-b90baee60c1f", 300),
  doctorPhone: u("photo-1576091160399-112ba8d25d1d", 1000),
  doctorsTeam: u("photo-1666214280557-f1b5022eb634", 1200),
  pharmacist: u("photo-1580281658626-ee379f3cce93", 1000),
  pills: u("photo-1631549916768-4119b2e5f926", 800),
  hospital: u("photo-1586773860418-d37222d8fce3", 1000),
  clinicRoom: u("photo-1551076805-e1869033e561", 1000),
  telehealthLaptop: u("photo-1576091160550-2173dba999ef", 1000),
} as const;

export const portraits = {
  amaka: "https://randomuser.me/api/portraits/women/44.jpg",
  tunde: "https://randomuser.me/api/portraits/men/32.jpg",
  bello: "https://randomuser.me/api/portraits/men/75.jpg",
  ngozi: "https://randomuser.me/api/portraits/women/68.jpg",
} as const;
