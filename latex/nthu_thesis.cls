\NeedsTeXFormat{LaTeX2e}
%\ProvidesClass{nthu_thesis}[2025/07  by NTHU LIB DSLIN]

\LoadClass[12pt, UTF8, openany,oneside, fontset=none]{ctexbook} % [thesis 修改] fontset=none：不載入 ctex 預設簡中字型(SimHei 等)

\usepackage{geometry}

%\usepackage{showframe} % for viewing margins 
\usepackage{pdfpages}


 % Options
\DeclareOption{master}{\gdef\@degreeZH{碩}}
\DeclareOption{doctor}{\gdef\@degreeZH{博}}
%\DeclareOption{nowatermark}{\gdef\nowatermark{1}}
\ProcessOptions\relax   %must be inserted after all the option-handling commands were typed.
%-------------------------------------------------------------
% [字體大小設定]
% Command	10pt	11pt	12pt
% \tiny	     5	6	6
% \scriptsize	7	8	8
%\footnotesize	8	9	10
%\small	9	10	10.95
%\normalsize (default)	10	10.95	12
%\large	12	12	14.4
%\Large	14.4	14.4	17.28
%\LARGE	17.28	17.28	20.74
%\huge	20.74	20.74	24.88
%\Huge	24.88	24.88	24.88

%-------------------------------------------------------------
% [字體設定]
% - \setmainfont{}          	襯線字體
% - \setsansfont{}          	非襯字體
% - \setmonofont{}          	等寬字體
% - \setCJKmainfont{}			中文襯線字體
% - \setCJKsansfont{}			中文非襯字體
% - \setCJKmonofont{}			中文等寬字體
%
\usepackage{anyfontsize}
\usepackage{fontspec} %加這個就可以設定字體
\setmainfont{Times New Roman} % Set font for Latin script (English)
\setsansfont{Arial}  %The elements that require a sans font
\setmonofont[Color={0019D4}]{Courier New} %Everything to be formatted with a monospaced (typewriter-like)


% Set font for Traditional Chinese and alternative  % AR PL KaitiM GB for 文鼎 PL 中楷
% [thesis 修改] 原 \setCJKmainfont{TW-Kai}（本機未安裝）→ 改用範本附的標楷體(DFKai-SB)，符合註冊組「中文 12 號標楷體」；無粗體字重故 AutoFakeBold
\setCJKmainfont[Path=fonts/chinese/, AutoFakeBold=2.5, AutoFakeSlant=0.2]{BiauKai.ttf}

% Set language to Traditional Chinese explicitly
 % ctexset configurationra
\ctexset{
  contentsname = 目次, % "Table of Contents" in Traditional Chinese
  appendixname = 附錄, % "Appendix" in Traditional Chinese
  listfigurename = 圖次,
  listtablename = 表次,
  bibname = 參考文獻, % Bibliography title
  tablename = 表,
  abstractname = 摘要,
  chapter={
    name = {第,章},
    %number = \arabic{chapter}, % Arabic numerals for clarity in thesis
      number = \chinese{chapter}, % or Chinese numerals 
    format = \huge\bfseries\centering, % ~18pt, bold, centered
    beforeskip = -1.0\baselineskip,
    afterskip = 0.5\baselineskip,
  },
  section={
    % name = {節},
    format = \Large\bfseries, % ~14pt, bold
    beforeskip = 0.5\baselineskip,
    afterskip = 0.5\baselineskip,
  },
  subsection={
    format = \large\bfseries, % ~12pt, bold
    beforeskip =0.5\baselineskip,
    afterskip = 0.5\baselineskip,
  }
}


\usepackage{emptypage}  %prevents page numbers and headings from appearing on empty pages.

% --------------------------------------------------
% 設定行距
\usepackage{setspace}
\setstretch{1.5}  % gives MS Word-like 1.5x spacing across fonts
% Set global line spacing (e.g., for English) %清大註冊組論文格式規定 中英文都是1.5
%\onehalfspacing % ~1.25x spacing only 


% Single spacing for specific elements
\AtBeginEnvironment{thebibliography}{\singlespacing} % Bibliography
\AtBeginEnvironment{figure}{\singlespacing} % Figure captions
\AtBeginEnvironment{table}{\singlespacing} % Table captions

\usepackage[skip=10pt plus1pt, indent=30pt]{parskip}

\usepackage{titlesec}  %for title spacing

%\titlespacing*{\chapter}{0pt}{-20pt}{15pt}
\titlespacing*{\chapter}
   {0pt}% left
   {-2em}% before
   {2em}% after

\xeCJKsetup{CJKglue=\hskip 0.2em plus 0.1em minus 0.1em} % set spacing between chinese characters and latin


\usepackage[style=ieee, citestyle=numeric-comp, doi=false]{biblatex}  % [thesis 修改] 引用合併寫法 [1, 3–5]；參考文獻不印 DOI；  參考文獻 這裡用 IEEE bibliography style here, can be change to plain (science), alpha, and abbrv, apa，ieeetr
\addbibresource{back/references.bib}
\usepackage[english]{babel}   %needed for above line
\DefineBibliographyExtras{english}{\uspunctuation} % [thesis 修改] IEEE：逗號置於引號內 “Title,”

\usepackage{amsmath, amsthm, amssymb}   % improve math presentation
% [thesis 修改] 數學式中之數字與英文字母改用 Times New Roman（使用者指定 2026-12-03：內文數字與英文一律 Times New Roman）
%   數字 → Times 正體、英文字母 → Times 斜體、\mathrm/\mathbf → Times；希臘字母與符號仍為 Computer Modern
\setmathrm{Times New Roman}
\setboldmathrm{Times New Roman}[BoldFont={* Bold}]
\edef\tnrfamily{\rmdefault}
\DeclareSymbolFont{tnrdigits}{TU}{\tnrfamily}{m}{n}
\SetSymbolFont{tnrdigits}{bold}{TU}{\tnrfamily}{b}{n}
\DeclareSymbolFont{tnrletters}{TU}{\tnrfamily}{m}{it}
\SetSymbolFont{tnrletters}{bold}{TU}{\tnrfamily}{b}{it}
% 於 \begin{document} 時才設定 mathcode（其他套件於文件開始時會重設數字之 mathcode，preamble 內之宣告會被覆蓋）
\AtBeginDocument{%
  \count@=`0 \loop \Umathcode\count@=7 \symtnrdigits \count@ \ifnum\count@<`9 \advance\count@\@ne\repeat
  \count@=`a \loop \Umathcode\count@=7 \symtnrletters \count@ \ifnum\count@<`z \advance\count@\@ne\repeat
  \count@=`A \loop \Umathcode\count@=7 \symtnrletters \count@ \ifnum\count@<`Z \advance\count@\@ne\repeat
}
\usepackage[normalem]{ulem}\usepackage{CJKulem} % [thesis 修改] normalem：\emph 維持斜體（期刊名不加底線）              % 下劃線、雙下劃線與波浪紋效果

\usepackage{booktabs}                   % 改善表格設置
\usepackage{tabularx} % extra features for tabular environment


\usepackage[allow-number-unit-breaks]{siunitx}
\sisetup{mode = text, reset-text-family = false, reset-text-series = false, reset-text-shape = false,
  inter-unit-product = \ensuremath{\cdot}} % [thesis 修改] 數字與單位用內文字體 Times New Roman（使用者指定 2026-12-03）；複合單位以點相乘，如 A·m²（使用者指定 2026-12-08）
\usepackage{hyphenat}

\usepackage[dvipsnames]{xcolor} %xcolor is more flexible, dvipsnames loads 68 named colors (CMYK)

\usepackage[colorlinks=true, urlcolor=blue, linkcolor=red]{hyperref}
%\usepackage[final]{hyperref} % adds hyper links inside the generated pdf file
\hypersetup{colorlinks=true,linkcolor=black,citecolor=black,filecolor=magenta,urlcolor=blue} % [thesis 修改] 引用編號改黑色

\usepackage{ragged2e} % for line alignment justify options
%\setlength{\parindent}{30pt}
\usepackage{indentfirst}
\usepackage{romannum}
\usepackage{scalefnt}

\usepackage{nomencl} % for symbols
\makenomenclature  %needed to couple with above line
\usepackage{glossaries} % for abbreviations
\makeglossaries


\usepackage{multirow}
\setlength{\arrayrulewidth}{0.3mm} %sets the thickness of the borders of the table. In the example is 0.5mm but you can use other units—see the article Lengths in LaTeX for a complete list.
\setlength{\tabcolsep}{18pt} %The space between the text and the left/right border of its containing cell is set to 18pt with this command. Again, you may use other units if needed.
\renewcommand{\arraystretch}{1.5} %The height of each row is set to 1.5 relative to its default height.


\usepackage{graphicx}           % figures need this
\graphicspath{ {./figures/} }% drag figures in this directory 

%\usepackage{background} % for full page image setting
\usepackage[width=.75\textwidth]{caption} %figure captions need this

% Caption settings
\captionsetup[figure]{name=圖, font=normalsize, labelfont=bf} % 10pt captions, bold label % ensures it doesn’t revert to "图".
\captionsetup[table]{name=表, font=normalsize, labelfont=bf} % Apply to tables if needed

\usepackage{wrapfig}  
\usepackage[labelformat=simple]{subcaption} %subfigure captions need this

\usepackage[absolute,overlay]{textpos}

\usepackage{enumitem} % Ensure proper handling of enumerate environments



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% define absolute path to images %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
\graphicspath{{./images/}}%
% if you like to seperate figures in each chapters
% \appendgraphicspath{{./figures/chapter01/}}
% \appendgraphicspath{{./figures/chapter02/}}
%\appendgraphicspath{{./figures/chapter03/}}
%\appendgraphicspath{{./figures/chapter04/}}
%\appendgraphicspath{{./figures/chapter05/}}
%\appendgraphicspath{{./figures/chapter10/}}



% Chapter format in TOC
% Preamble and settings
\usepackage{tocloft}  % Added for TOC customization

% Configure TOC title format with tocloft
\setlength{\cftbeforetoctitleskip}{1\baselineskip} % Space before TOC title
\setlength{\cftaftertoctitleskip}{1\baselineskip} % Space after TOC title
% Increase font size of chapter titles in TOC
\renewcommand{\cftchapfont}{\large\bfseries} % ~18pt,Larger, (bold) chapter titles in TOC

% TOC title formatting
\renewcommand{\cfttoctitlefont}{\Huge\bfseries\centering}
%\renewcommand{\cfttoctitlefont}{\hspace*{\fill}\Huge\bfseries}
\renewcommand{\cftaftertoctitle}{\hspace*{\fill}}


\setcounter{tocdepth}{2}                   % 設定目錄深度
\setcounter{secnumdepth}{2}                % 設定編號深度
% Insert table of contents
%\setcounter{tocdepth}{-1} -- only parts
%\setcounter{tocdepth}{0} -- only parts and chapters
%\setcounter{tocdepth}{1} -- part,chapters,sections
%\setcounter{tocdepth}{2} -- part,chapters,sections, subsections
%\setcounter{tocdepth}{3} -- part,chapters,sections, subsections,sub


% [附錄]
% \appendix{NUM}{TITLE}
%
\usepackage[titletoc,toc,title]{appendix}
\usepackage{blindtext}

% [thesis 修改] 浮動體放置參數（使用者指定 2026-12-07）：圖表盡量與文字同頁、順著文字排下來，避免整頁只放圖
%   配合內文 \begin{figure}[!htb]（不允許 p = 獨立圖頁）；放寬每頁可放圖之比例
\renewcommand{\topfraction}{0.9}
\renewcommand{\bottomfraction}{0.8}
\renewcommand{\textfraction}{0.07}
\renewcommand{\floatpagefraction}{0.85}
\setcounter{topnumber}{3}
\setcounter{bottomnumber}{3}
\setcounter{totalnumber}{5}

% [thesis 修改] 圖表不得越過節／小節界線（使用者指定 2026-12-07：圖 2.8、2.9 曾漂到 §2.2 之後）：
%   placeins [section] 於每個 \section 前放 \FloatBarrier；下段再對 \subsection 套用同一機制（placeins 文件所附做法）
\usepackage[section]{placeins}
\makeatletter
\AtBeginDocument{%
  \expandafter\renewcommand\expandafter\subsection\expandafter{%
    \expandafter\@fb@secFB\subsection}%
}
\makeatother
