%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Zhovten Games Game Studio Article
% LaTeX Class
% Version 1.1 (October 22, 2025)
%
% This template was created by:
% Vel (enquiries@latextypesetting.com)
% LaTeXTypesetting.com
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%----------------------------------------------------------------------------------------
%	CLASS CONFIGURATION
%----------------------------------------------------------------------------------------

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{ZGCoreArticle_2026}[2026/03/20 Zhovten Games Game Studio Core Article Class v1.0]

\DeclareOption*{\PassOptionsToClass{\CurrentOption}{extarticle}} % Pass through any extra options specified to the base class
\ProcessOptions\relax % Process class options

\LoadClass[9pt]{extarticle} % Load the base class

%----------------------------------------------------------------------------------------
%	REQUIRED PACKAGES AND MISC CONFIGURATIONS
%----------------------------------------------------------------------------------------

\usepackage{graphicx} % Required for including images
\usepackage{etoolbox} % Required for toggles used by class internals
\newtoggle{introduction}
\togglefalse{introduction}
\IfFileExists{bookmark.sty}{\usepackage{bookmark}}{\usepackage{hyperref}} % Required for links used in title block
\graphicspath{{template/Figures/}{./}} % Specifies where to look for included images (trailing slash required)

\setlength{\parindent}{0pt} % Paragraph indentation
\setlength{\parskip}{7pt} % Vertical space between paragraphs

\linespread{1.2} % Increase default line spacing (leading)

\usepackage[marginal, bottom]{footmisc} % Force footnotes to the left margin and bottom of the page
%\setlength{\footnotemargin}{6pt} % Horizontal space between the footnote marker and text

%----------------------------------------------------------------------------------------
%	MARGINS
%----------------------------------------------------------------------------------------

\usepackage[
	paperwidth=156mm, % Paper width
	paperheight=234mm, % Paper height
	twoside, % Differentiate between even and odd pages
	top=3.5cm, % Top margin
	bottom=2cm, % Bottom margin
	left=2cm, % Left margin
	right=2cm, % Right margin
	footskip=1.4cm, % Space from the bottom margin to the baseline of the footer
	headsep=0.6cm, % Space from the top margin to the baseline of the header
	headheight=0.5cm, % Height of the header
	%showframe % Uncomment to show frames around the margins for debugging purposes
]{geometry}

\makeatletter
\newcommand{\leftmarginwidth}{\Gm@lmargin} % Store the left margin width for use elsewhere
\makeatother

%----------------------------------------------------------------------------------------
%	FONTS
%----------------------------------------------------------------------------------------

\usepackage{fontspec} % Required for specifying custom fonts

\defaultfontfeatures{Ligatures=TeX} % To support LaTeX ligatures (e.g. `` and --)

%----------------------------------------------------------------------------------------
%   LOCAL FONT PROFILES
%----------------------------------------------------------------------------------------
% Keep font selection centralized so that replacing project fonts requires
% editing only these declarations.
\newcommand{\ZGSetMainSerifFallbackFont}{
	\PackageWarningNoLine{ZGCoreArticle_2026}{
		Gentium bold font files are not fully installed.\MessageBreak
		Fallback mode is enabled for the main serif family.\MessageBreak
		Provide Gentium-Bold.ttf and Gentium-BoldItalic.ttf\MessageBreak
		in template/Fonts/Gentium to restore full bold rendering
	}
	\setmainfont{Gentium-Regular.ttf}[
		Path=template/Fonts/Gentium/,
		ItalicFont=Gentium-Italic.ttf,
	]
}

\newcommand{\ZGSetMainSerifFont}{
	\IfFileExists{template/Fonts/Gentium/Gentium-Bold.ttf}{
		\IfFileExists{template/Fonts/Gentium/Gentium-BoldItalic.ttf}{
			\setmainfont{Gentium-Regular.ttf}[
				Path=template/Fonts/Gentium/,
				ItalicFont=Gentium-Italic.ttf,
				BoldFont=Gentium-Bold.ttf,
				BoldItalicFont=Gentium-BoldItalic.ttf,
			]
		}{
			\ZGSetMainSerifFallbackFont
		}
	}{
		\ZGSetMainSerifFallbackFont
	}
}

\newcommand{\ZGSetHeadingSansFont}{
	\newfontfamily{\ZGHeadingSans}{IBMPlexSans-Regular.otf}[
		Path=template/Fonts/IBMPlex/,
		BoldFont=IBMPlexSans-Bold.otf,
		ItalicFont=IBMPlexSans-Italic.otf,
		BoldItalicFont=IBMPlexSans-BoldItalic.otf,
	]
}

\newcommand{\ZGSetPunctuationSerifFont}{
	\newfontfamily{\ZGPunctuationSerif}{Gentium-Regular.ttf}[
		Path=template/Fonts/Gentium/,
		ItalicFont=Gentium-Italic.ttf,
	]
}

\newcommand{\ZGSetUiSansFont}{
	\newfontfamily{\ZGUiSans}{IBMPlexSans-Regular.otf}[
		Path=template/Fonts/IBMPlex/,
		BoldFont=IBMPlexSans-Bold.otf,
		ItalicFont=IBMPlexSans-Italic.otf,
		BoldItalicFont=IBMPlexSans-BoldItalic.otf,
	]
}

\ZGSetMainSerifFont

\ZGSetHeadingSansFont
\ZGSetPunctuationSerifFont
\ZGSetUiSansFont

% Backward-compatible aliases for legacy class commands.
\let\FiraSans\ZGHeadingSans
\let\IBMPlexSans\ZGUiSans
\let\liberation\ZGPunctuationSerif

%----------------------------------------------------------------------------------------
%   OPTIONAL CJK SUPPORT (project-local)
%----------------------------------------------------------------------------------------
% This avoids relying on system font discovery (fontconfig), which may be broken
% on some machines. If the font file is present in template/Fonts, we load it
% directly.
\IfFileExists{template/Fonts/BabelStoneHan.ttf}{
	\RequirePackage[AutoFakeBold=true,AutoFallBack=true]{xeCJK}
	\xeCJKDeclareSubCJKBlock{PrivateZone}{ "F713 }
	\IfFontExistsTF{HanaMinB}{
		\setCJKmainfont[
			Path=template/Fonts/,
			FallBack=HanaMinB
		]{BabelStoneHan.ttf}
	}{
		\setCJKmainfont[
			Path=template/Fonts/
		]{BabelStoneHan.ttf}
	}
}{}

%----------------------------------------------------------------------------------------
%	HEADERS AND FOOTERS
%----------------------------------------------------------------------------------------

\usepackage{fancyhdr} % Required for customizing headers and footers
\pagestyle{fancy} % Enable custom headers and footers

\renewcommand{\headrulewidth}{0pt} % Top horizontal rule thickness

\fancyhf{} % Clear default headers/footers

\fancyhead[RE]{\small\MakeUppercase{\headertitle}} % Right even page header
\fancyhead[LO]{\small\MakeUppercase{\articleauthorsheaders}} % Left odd page header
\fancyhead[LE, RO]{\small\thepage} % Left even and right odd page header

%----------------------------------------------------------------------------------------
%	SECTIONS
%----------------------------------------------------------------------------------------

\usepackage[nobottomtitles]{titlesec} % Required for modifying sections, passing the option to avoid titles in the bottom of the page

\setcounter{secnumdepth}{0} % Don't number sections at any level

%------------------------------------------------

\titleformat
	{\section} % Section type being modified
	[block] % Section layout type, can be: hang, block, display, runin, leftmargin, rightmargin, drop, wrap, frame
	{\raggedright\linespread{1}\fontsize{16pt}{16pt}\selectfont\FiraSans\bfseries} % Text formatting of the whole section, i.e. label and title
	{\thesection} % Section label (e.g. number) and its formatting
	{5pt} % Horizontal space between the section label and title
	{} % Code before the section title
	[\vspace{-0.8\baselineskip}\hspace*{-\leftmarginwidth}\hspace*{-\leftmarginwidth}\textcolor{ZGprimary}{\rule{\paperwidth}{1pt}}] % Code for the rule after the section title

\titlespacing*{\section}{0pt}{\baselineskip}{-3pt} % Spacing around section titles, the order is: left, before and after

%------------------------------------------------

\titleformat
	{\subsection} % Section type being modified
	[block] % Section layout type, can be: hang, block, display, runin, leftmargin, rightmargin, drop, wrap, frame
	{\raggedright\linespread{1}\fontsize{14pt}{14pt}\selectfont\FiraSans\bfseries} % Text formatting of the whole section, i.e. label and title
	{\thesubsection} % Section label (e.g. number) and its formatting
	{5pt} % Horizontal space between the section label and title
	{} % Code before the section title
	[] % Code after the section title

\titlespacing*{\subsection}{0pt}{8pt}{0pt} % Spacing around section titles, the order is: left, before and after

%------------------------------------------------

\titleformat
	{\subsubsection} % Section type being modified
	[block] % Section layout type, can be: hang, block, display, runin, leftmargin, rightmargin, drop, wrap, frame
	{\raggedright\linespread{1}\fontsize{12pt}{12pt}\selectfont\FiraSans\bfseries} % Text formatting of the whole section, i.e. label and title
	{\thesubsubsection} % Section label (e.g. number) and its formatting
	{5pt} % Horizontal space between the section label and title
	{} % Code before the section title
	[] % Code after the section title

\titlespacing*{\subsubsection}{0pt}{8pt}{0pt} % Spacing around section titles, the order is: left, before and after


%----------------------------------------------------------------------------------------
%	TABLES
%----------------------------------------------------------------------------------------

\usepackage[usenames, svgnames]{xcolor} % Required for defining and using custom colors

\usepackage{booktabs} % Required for better horizontal rules in tables

\usepackage{array} % Required for manipulating table columns

\renewcommand{\arraystretch}{1.5} % Increase the height of table rows

\newcolumntype{R}[1]{>{\raggedleft\arraybackslash}p{#1}} % Define a new right-aligned paragraph column type
\newcolumntype{L}[1]{>{\raggedright\arraybackslash}p{#1}} % Define a new left-aligned (no justification) paragraph column type
\newcolumntype{C}[1]{>{\centering\arraybackslash}p{#1}} % Define a new centered paragraph column type

\usepackage{longtable} % Required for tables that can span multiple pages
\setlength{\LTleft}{0pt} % Whitespace to the left of longtables


\usepackage{colortbl} % Required for coloring table row/cell backgrounds 
\arrayrulecolor{ZGprimary} % Table rule color

%----------------------------------------------------------------------------------------
%	CAPTIONS
%----------------------------------------------------------------------------------------

\usepackage{caption} % Required for customizing captions

\captionsetup{format=hang,justification=raggedright,singlelinecheck=false} % Caption text to hang to the right of the label, including the cases when the caption fits on a single line
\captionsetup[figure]{name={Fig.}} % Fig. instead of Figure
\captionsetup[table]{name={Tab.}} % Tab. instead of Table
\captionsetup{labelsep=none} % Remove the default separator in favor of the one added in the box
\captionsetup{font=small} % Reduce captions font size

\DeclareCaptionLabelFormat{tabbox}{\raisebox{-3pt}{\begin{captionlabelbox}#1\hspace{2pt}#2:\end{captionlabelbox}}\hspace{6pt}} % Define a caption style for tables to put the label in a box
\captionsetup[table]{labelformat=tabbox} % Set the label format for tables to use the box
\DeclareCaptionLabelFormat{figbox}{\raisebox{-4.5pt}{\begin{captionlabelbox}#1\hspace{2pt}#2:\end{captionlabelbox}}\hspace{6pt}} % Define a caption style for figures to put the label in a box
\captionsetup[figure]{labelformat=figbox} % Set the label format for figures to use the box

%----------------------------------------------------------------------------------------
%	LISTS
%----------------------------------------------------------------------------------------

\usepackage{enumitem} % Required for list customization

\setlist{itemsep=0pt, topsep=0pt} % Customize spacing around and inside lists

%----------------------------------------------------------------------------------------
%	LINKS
%----------------------------------------------------------------------------------------

% Temporarily moved this section into the pandoc LaTex template -- YG
% \usepackage{hyperref} % Required for links

% \hypersetup{
%	colorlinks=true, % Whether to color the text of links
%	urlcolor=ZGprimary, % Color for \url and \href links
%	linkcolor=ZGprimary, % Color for \nameref links
%	citecolor=ZGprimary, % Color of reference citations
%
%}

%----------------------------------------------------------------------------------------
%	ARTICLE TITLE SECTION
%----------------------------------------------------------------------------------------

\newcommand{\titlesection}{ % Command to output the title section of the article on the first page
	\thispagestyle{empty} % Suppress headers and footers on this page

	\vspace*{-3cm} % Pull logo into the top margin
	
	\noindent\minipage[t]{0.48\textwidth}
		\vspace{0pt} % Hack to ensure correct vertical alignment
		\includegraphics[width=4.0cm]{\zglogofile} % Journal logo
	\endminipage
	\hfill
	\minipage[t]{0.48\textwidth}
		\vspace{0pt} % Hack to ensure correct vertical alignment
		\raggedleft % Right align
		\scriptsize % Reduce font size
		\IBMPlexSans % Use the Fira Sans font
		
		\vspace{0.3em}
		\textbf{\zgjournalname}\\
		\articleyear, \articlevolumeandissue  % Year, volume, and issue
		\smallskip % Small vertical break
		
		
		ISSN: \zgjournalissn\\ % print ISSN
		e-ISSN: \zgjournaleissn\\ % online ISSN
		\href{\zgjournalurl}{\nolinkurl{\zgjournalurl}} % Journal URL
	\endminipage
	
	\vspace{1.25cm} % Vertical whitespace

	\noindent{\FiraSans\fontsize{26pt}{24pt}\selectfont\raggedright\textbf{\articletitle}\par} % Article title
	
	\medskip % Vertical whitespace
	
	\noindent\minipage[t]{0.68\textwidth} % Left column width
		\raggedright % Suppress hyphenation
		\articleauthors % Author(s)
		
		{\footnotesize Published under the Creative Commons Attribution-ShareAlike 4.0 license.}
	\endminipage
	\hfill
	\minipage[t]{0.32\textwidth} % Right column width
		\raggedleft % Right align
		
		DOI: \href{https://www.doi.org/\DOI}{\DOI} % DOI
		
		\medskip % Vertical whitespace
		
	%	$if(author1)$\raisebox{-6.7em}{$endif$\includegraphics[width=2.25cm]{template/Figures/cc-by-sa.pdf}$if(author1)$}$endif$ % Creative commons license badge
	\ccbox
	
	\endminipage

	\iftoggle{introduction}{%don't draw the abstract box if 'introduction' is on
	}{%display the abstract box otherwise

	\begin{abstractbox}
		\textbf{Abstract:} \articleabstract % Abstract text
	\end{abstractbox}
	
	\noindent\textbf{Keywords:} \keywords % Keywords
	}
}

\newcommand{\articleauthor}[3]{ % Command to output each author in the title section
	{\fontsize{16pt}{16pt}\selectfont #1}\\ % Author name
	#2\\ % Author institution and contact information
	#3 % ORCID logo and link

	\medskip % Vertical whitespace
}

%----------------------------------------------------------------------------------------
%	CUSTOM BOX
%----------------------------------------------------------------------------------------

\usepackage[most]{tcolorbox} % Required for colored boxes

\newtcolorbox{abstractbox}{
	colback=ZGabstractbg, % Box content background color
	coltext=black, % Box content text color
	boxrule=0pt, % Hide outer frame
	sharp corners, % Don't round corners
	left=4pt, % Left internal margin
	right=4pt, % Right internal margin
	top=4pt, % Top internal margin
	bottom=4pt, % Bottom internal margin
	enlarge top by=4pt, % Padding above
	enlarge bottom by=2pt, % Padding below
	breakable, % Allow breaking this box across pages
}

\newtcolorbox{captionlabelbox}{
	width=1.1cm, % Fixed box width
	colback=ZGprimary, % Box content background color
	coltext=white, % Box content text color
	boxrule=0pt, % Hide outer frame
	sharp corners, % Don't round corners
	left=0pt, % Left internal margin
	right=0pt, % Right internal margin
	top=0pt, % Top internal margin
	bottom=0pt, % Bottom internal margin
	halign=center, % Horizontally center
}

%----------------------------------------------------------------------------------------
%	CUSTOM COMMANDS
%----------------------------------------------------------------------------------------

\newcommand{\articletitle}[1]{\renewcommand{\articletitle}{#1}}
\newcommand{\headertitle}[1]{\renewcommand{\headertitle}{#1}}
\newcommand{\articlevolume}[1]{\renewcommand{\articlevolume}{#1}}
\newcommand{\articlevolumeandissue}[1]{\renewcommand{\articlevolumeandissue}{#1}}
\newcommand{\articleauthors}[1]{\renewcommand{\articleauthors}{#1}}
\newcommand{\ccbox}[1]{\renewcommand{\ccbox}{#1}}
\newcommand{\orcidlogo}[1]{\renewcommand{\orcidlogo}{#1}}
\newcommand{\articleauthorsheaders}[1]{\renewcommand{\articleauthorsheaders}{#1}}
\newcommand{\articleyear}[1]{\renewcommand{\articleyear}{#1}}
\newcommand{\DOI}[1]{\renewcommand{\DOI}{#1}}
\newcommand{\keywords}[1]{\renewcommand{\keywords}{#1}}
\newcommand{\articleabstract}[1]{\renewcommand{\articleabstract}{#1}}
