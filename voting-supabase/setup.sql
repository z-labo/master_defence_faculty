-- New dedicated project only. Enroll Auth users in r8_members via dashboard.
begin;
create table public.r8_members (
  id uuid primary key references auth.users(id),
  display_name text unique not null
);
create table public.r8_admins (id uuid primary key references public.r8_members(id));
alter table public.r8_admins enable row level security;
revoke all on public.r8_admins from public,anon,authenticated;
grant select on public.r8_admins to authenticated;
create policy self_admin on public.r8_admins for select to authenticated using(id=(select auth.uid()));
create table public.r8_program (
  id smallint primary key, day_label text not null, start_time time not null,
  presenter text not null, title text not null
);
create table public.r8_scores (
  voter uuid not null default auth.uid() references public.r8_members(id),
  presentation smallint not null references public.r8_program(id),
  score smallint check (score between 0 and 5), -- null = excluded
  primary key (voter,presentation)
);
create index r8_scores_presentation on public.r8_scores(presentation);
alter table public.r8_members enable row level security;
alter table public.r8_program enable row level security;
alter table public.r8_scores enable row level security;
revoke all on public.r8_members,public.r8_program,public.r8_scores from public,anon,authenticated;
grant select on public.r8_members,public.r8_program,public.r8_scores to authenticated;
grant insert,update on public.r8_scores to authenticated;
create policy member_self on public.r8_members for select to authenticated
 using (id=(select auth.uid()) or exists(select 1 from public.r8_admins));
create policy program_members on public.r8_program for select to authenticated
 using (exists(select 1 from public.r8_members where id=(select auth.uid())));
create policy scores_read on public.r8_scores for select to authenticated
 using (voter=(select auth.uid()) or exists(select 1 from public.r8_admins where id=(select auth.uid())));
create policy scores_insert on public.r8_scores for insert to authenticated
 with check (voter=(select auth.uid()));
create policy scores_update on public.r8_scores for update to authenticated
 using (voter=(select auth.uid())) with check (voter=(select auth.uid()));
insert into public.r8_program values
(1, '2/8 (月)', '10:10', '万木 宏一郎', '白色光回折を目指したエバネッセント光露光による体積型回折格子作製法の提案'),
(2, '2/8 (月)', '10:30', '齋藤 陸', '体積ホログラフィック光学素子を用いた微細モーションセンサーの検討'),
(3, '2/8 (月)', '10:50', '守友 遼太郎', '多重露光と位相制御による体積ホログラフィック光学素子の光学的写像機能'),
(4, '2/8 (月)', '11:10', '蓮見 航大', '音響FDTD法を用いた音場シミュレーションと可視化'),
(5, '2/8 (月)', '12:30', '庄子 茉名斗', 'アゾベンゼン添加ポリマーを用いた書き換え可能な偏光体積ホログラム'),
(6, '2/8 (月)', '12:50', 'LI MENGJIE', 'Internal Lorentz Force Distribution and Photo-Induced Deformation Behavior of セッション2                                                                               Azobenzene Microparticles (アゾベンゼン微粒子における内部ローレンツ力の分布と光誘起変形)'),
(7, '2/8 (月)', '13:10', '石原 賢', '体積ホログラフィック光学素子を用いた個人型および共有型画像表示方式の検討'),
(8, '2/8 (月)', '13:30', '大森 翔太', 'ARグラス用ホログラフィック導光板におけるグレーティング分布の最適化'),
(9, '2/8 (月)', '13:50', '猪野 樹', 'ホログラフィックメモリーにおけるページ間クロストークを利用した位相信号検出'),
(10, '2/8 (月)', '14:30', '山田 凌大', '自由曲面形状を有する空中映像の形成とそのインタラクティブ操作に関する研究'),
(11, '2/8 (月)', '14:50', '色摩 岳', '光学シースルー構造の空中ディスプレイを用いた視点位置によらない3D表示に関する研究'),
(12, '2/8 (月)', '15:10', '関根 有沙', '周囲環境が空中・水中映像の立体感に与える効果に関する研究'),
(13, '2/8 (月)', '15:30', '村上 あず', '水中ディスプレイを用いた水中環境および水生生物の体格計測に関する研究'),
(14, '2/8 (月)', '16:10', '瀧澤 知也', '自己修復機能を有する着脱可能な自己形成光導波路'),
(15, '2/8 (月)', '16:30', '田中 翔', '撮像用ハイパークロマティックレンズの設計と非走査3次元計測への応用'),
(16, '2/8 (月)', '16:50', '小林 優希', 'Ag系ナノ複合体の方向選択的光学応答における電磁多重極の役割'),
(17, '2/9 (火)', '10:00', '宇野木 草汰', 'ホログラフィックビーム成形を用いた光造形'),
(18, '2/9 (火)', '10:20', '戸田 悠仁', '計算機ホログラムを用いた斜め集光ビームの生成'),
(19, '2/9 (火)', '10:40', '遠藤 統伍', '3Dガウシアンスプラッティングに基づくレーザー生成体積像の設計'),
(20, '2/9 (火)', '11:00', '櫻井 陽央', 'レーザー励起光源の空中配置を用いた物体形状計測'),
(21, '2/9 (火)', '11:20', '渡辺 竣斗', '集光フェムト秒レーザーパルス照射により生成されるガラス表面圧力波の干渉計測'),
(22, '2/9 (火)', '12:40', '赤星 遼馬', 'レーザー加工機へのディジタルホログラフィック顕微鏡の組み込み'),
(23, '2/9 (火)', '13:00', '尾形 圭', 'レーザー生成現象のポンプ・プローブ干渉イメージング'),
(24, '2/9 (火)', '13:20', '染田 裕輝', 'フェムト秒レーザー表面加工によるフォトディテクタの光電変換特性の変化'),
(25, '2/9 (火)', '14:00', '狩野 陸人', '二次元多段衝突噴流における壁面噴流に及ぼす幾何学的条件'),
(26, '2/9 (火)', '14:20', '小助川 界', '二次元多段傾斜衝突噴流の流動特性と傾斜による影響'),
(27, '2/9 (火)', '14:40', '岩谷 秀人', '動画解析を用いたヒメボタルの同期明滅についての研究'),
(28, '2/9 (火)', '15:00', '鈴木 蒼生', '常温・低温条件下におけるメダカ胚の血流PIV計測'),
(29, '2/10 (水)', '10:00', '溝上 頼輝', '分光偏光イメージングに向けた多焦点メタレンズアレイ'),
(30, '2/10 (水)', '10:20', '上田 拓人', '不規則なメタ原子配置による多波長メタレンズの設計'),
(31, '2/10 (水)', '10:40', '佐藤 奏空', 'データハイディングを用いたRGB画像への分光偏光情報の埋め込み'),
(32, '2/10 (水)', '11:20', '石崎 大地', '無染色病理標本の段階的なマルチドメイン疑似染色'),
(33, '2/10 (水)', '11:40', '小須田 亮祐', '空間的露光変化における飽和画素を考慮したD-VTGV正則化によるHDR再構成'),
(34, '2/10 (水)', '12:00', '渡邊 瑞己', '実環境を考慮した分光偏光画像のデモザイク'),
(35, '2/10 (水)', '13:20', '本橋 昌樹', 'ライン型空間光変調素子を用いたパルス毎ビーム成形によるレーザー加工'),
(36, '2/10 (水)', '13:40', '高橋 歩武', '走査型多点レーザー照射によるガラスの穴加工'),
(37, '2/10 (水)', '14:00', '伊賀 駿耶', '光散乱にもとづく深層学習を用いたレーザー誘起ナノ構造の推定'),
(38, '2/10 (水)', '14:20', '藤木 大夢', '光干渉計を用いたホログラフィックレーザー加工の形状フィードバック制御');
commit;
select count(*) as expected_38 from public.r8_program;
