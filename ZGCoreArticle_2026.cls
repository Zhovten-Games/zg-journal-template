%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Zhovten Games Game Studio Article
% LaTeX Class
% Version 1.1 (October 22, 2025)
%
% Modified by Sam Starling (www.linkedin.com/in/sam-starling/, ORCID: https://orcid.org/0009-0009-2621-6372)
%
% This template was created by:
% Vel (enquiries@latextypesetting.com)
% LaTeXTypesetting.com
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%----------------------------------------------------------------------------------------
% CLASS CONFIGURATION
%----------------------------------------------------------------------------------------

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{ZGCoreArticle_2026}[2026/03/20 Zhovten Games Game Studio Core Article Class v1.0]

% Pass class options through to the base article implementation.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{extarticle}} % Pass through any extra options specified to the base class
\ProcessOptions\relax % Process class options

\LoadClass[9pt]{extarticle} % Load the base class


%----------------------------------------------------------------------------------------
% PACKAGE DEPENDENCIES AND GLOBAL SETTINGS
%----------------------------------------------------------------------------------------

\usepackage{graphicx} % Required for including images
\usepackage{etoolbox} % Required for class toggles and \ifstrempty guards in title metadata blocks
% Feature toggles and title-link assets.
\newtoggle{introduction}
\togglefalse{introduction}
\IfFileExists{bookmark.sty}{\usepackage{bookmark}}{\usepackage{hyperref}} % Required for links used in title block
\graphicspath{{template/Figures/}{./}} % Specifies where to look for included images (trailing slash required)

% Global paragraph and leading defaults.
\setlength{\parindent}{0pt} % Paragraph indentation
\setlength{\parskip}{7pt} % Vertical space between paragraphs
\linespread{1.2} % Increase default line spacing (leading)

% Page-break typography.
% Keep ordinary hyphenation available within a page, but do not allow
% a page break immediately after a hyphenated line.
\brokenpenalty=10000

% Avoid single paragraph lines stranded at the top or bottom of a page.
\widowpenalty=10000
\clubpenalty=10000

% Footnote placement.
\usepackage[marginal, bottom]{footmisc} % Force footnotes to the left margin and bottom of the page
%\setlength{\footnotemargin}{6pt} % Horizontal space between the footnote marker and text


%----------------------------------------------------------------------------------------
% LAYOUT AND PAGE GEOMETRY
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
% FONT DEPENDENCIES
%----------------------------------------------------------------------------------------

\usepackage{fontspec} % Required for specifying custom fonts
\defaultfontfeatures{Ligatures=TeX} % To support LaTeX ligatures (e.g. `` and --)


%----------------------------------------------------------------------------------------
% LOCAL LATIN FONT PROFILES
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

\newcommand{\ZGSetCodeMonoFont}{
	\setmonofont{IBMPlexMono-Regular.otf}[
		Path=template/Fonts/IBMPlex/,
		BoldFont=IBMPlexMono-Bold.otf,
		ItalicFont=IBMPlexMono-Italic.otf,
		BoldItalicFont=IBMPlexMono-BoldItalic.otf,
		Scale=MatchLowercase,
	]
}

% Activate local Latin font families.
\ZGSetMainSerifFont
\ZGSetHeadingSansFont
\ZGSetPunctuationSerifFont
\ZGSetUiSansFont
\ZGSetCodeMonoFont

% Backward-compatible aliases for legacy class commands.
\let\FiraSans\ZGHeadingSans
\let\IBMPlexSans\ZGUiSans
\let\liberation\ZGPunctuationSerif

% CJK package setup is generic class infrastructure, not Pandoc compatibility.
\RequirePackage[AutoFakeBold=true,AutoFallBack=true]{xeCJK}
\xeCJKDeclareSubCJKBlock{PrivateZone}{ "F713 }


%----------------------------------------------------------------------------------------
% OPTIONAL CJK SUPPORT (project-local, profile-based)
%----------------------------------------------------------------------------------------
% CJK support is profile-driven:
% - off     : disable CJK setup
% - legacy  : BabelStoneHan + HanaMinB fallback (if present)
% - jp/sc/tc/kr : profile-specific Noto Sans CJK primary + legacy fallback
% - auto    : select the first installed profile in fixed order
%             jp -> sc -> tc -> kr, then fallback to legacy
%
% This preserves the legacy wide-coverage path for rare glyphs while allowing
% language-prioritized primary fonts for Japanese/Chinese/Korean text.

% Profile defaults and font file names.
\newcommand{\ZGCJKProfile}{legacy}

\newcommand{\ZGCJKLegacyFontFile}{BabelStoneHan.ttf}
\def\ZGCJKPrimaryFontFile{}

\newcommand{\ZGCJKFontJP}{NotoSansCJKjp-Regular.otf}
\newcommand{\ZGCJKFontSC}{NotoSansCJKsc-Regular.otf}
\newcommand{\ZGCJKFontTC}{NotoSansCJKtc-Regular.otf}
\newcommand{\ZGCJKFontKR}{NotoSansCJKkr-Regular.otf}

\newif\ifZGCJKEnabled
\ZGCJKEnabledfalse

% CJK profile activation helpers.
\newcommand{\ZGEnableCJKPackage}{
	\ifZGCJKEnabled\else
		\ZGCJKEnabledtrue
	\fi
}

\newcommand{\ZGSetCJKMainFontWithLegacyFallback}[1]{
	\IfFileExists{template/Fonts/#1}{
		\ZGEnableCJKPackage
		\IfFileExists{template/Fonts/\ZGCJKLegacyFontFile}{
			\setCJKmainfont[
				Path=template/Fonts/,
				FallBack={\ZGCJKLegacyFontFile}
			]{#1}
		}{
			\setCJKmainfont[
				Path=template/Fonts/
			]{#1}
		}
		\ClassInfo{ZGCoreArticle_2026}{CJK profile active with primary font: #1}
	}{
		\ClassWarningNoLine{ZGCoreArticle_2026}{
			Requested CJK primary font not found: #1.\MessageBreak
			Falling back to legacy CJK configuration
		}
		\ZGConfigureLegacyCJK
	}
}

\newcommand{\ZGConfigureLegacyCJK}{
	\IfFileExists{template/Fonts/\ZGCJKLegacyFontFile}{
		\ZGEnableCJKPackage
		\IfFontExistsTF{HanaMinB}{
			\setCJKmainfont[
				Path=template/Fonts/,
				FallBack=HanaMinB
			]{\ZGCJKLegacyFontFile}
			\ClassInfo{ZGCoreArticle_2026}{CJK legacy fallback includes HanaMinB}
		}{
			\setCJKmainfont[
				Path=template/Fonts/
			]{\ZGCJKLegacyFontFile}
			\ClassInfo{ZGCoreArticle_2026}{CJK legacy fallback uses BabelStoneHan only}
		}
		\ClassInfo{ZGCoreArticle_2026}{CJK profile active: legacy}
	}{
		\ClassWarningNoLine{ZGCoreArticle_2026}{
			Legacy CJK font not found: template/Fonts/\ZGCJKLegacyFontFile.\MessageBreak
			CJK glyph coverage disabled
		}
	}
}

% Auto profile resolution follows the documented JP -> SC -> TC -> KR order.
\newcommand{\ZGResolveAutoCJKProfile}{
	\IfFileExists{template/Fonts/\ZGCJKFontJP}{
		\def\ZGCJKPrimaryFontFile{\ZGCJKFontJP}
	}{
		\IfFileExists{template/Fonts/\ZGCJKFontSC}{
			\def\ZGCJKPrimaryFontFile{\ZGCJKFontSC}
		}{
			\IfFileExists{template/Fonts/\ZGCJKFontTC}{
				\def\ZGCJKPrimaryFontFile{\ZGCJKFontTC}
			}{
				\IfFileExists{template/Fonts/\ZGCJKFontKR}{
					\def\ZGCJKPrimaryFontFile{\ZGCJKFontKR}
				}{
					\def\ZGCJKPrimaryFontFile{}
				}
			}
		}
	}
}

\newcommand{\ZGConfigureCJKFonts}{
	\def\ZGProfileOff{off}
	\def\ZGProfileLegacy{legacy}
	\def\ZGProfileAuto{auto}
	\def\ZGProfileJP{jp}
	\def\ZGProfileSC{sc}
	\def\ZGProfileTC{tc}
	\def\ZGProfileKR{kr}

	\ifx\ZGCJKProfile\ZGProfileOff
		\ClassInfo{ZGCoreArticle_2026}{CJK profile active: off}
	\else
		\ifx\ZGCJKProfile\ZGProfileLegacy
			\ZGConfigureLegacyCJK
		\else
			\ifx\ZGCJKProfile\ZGProfileJP
				\ZGSetCJKMainFontWithLegacyFallback{\ZGCJKFontJP}
			\else
				\ifx\ZGCJKProfile\ZGProfileSC
					\ZGSetCJKMainFontWithLegacyFallback{\ZGCJKFontSC}
				\else
					\ifx\ZGCJKProfile\ZGProfileTC
						\ZGSetCJKMainFontWithLegacyFallback{\ZGCJKFontTC}
					\else
						\ifx\ZGCJKProfile\ZGProfileKR
							\ZGSetCJKMainFontWithLegacyFallback{\ZGCJKFontKR}
						\else
							\ZGResolveAutoCJKProfile
							\ifx\ZGCJKPrimaryFontFile\empty
								\ZGConfigureLegacyCJK
							\else
								\ZGSetCJKMainFontWithLegacyFallback{\ZGCJKPrimaryFontFile}
							\fi
						\fi
					\fi
				\fi
			\fi
		\fi
	\fi
}

\AtEndPreamble{\ZGConfigureCJKFonts}


%----------------------------------------------------------------------------------------
% HEADERS AND FOOTERS
%----------------------------------------------------------------------------------------

% Running header/footer setup.
\usepackage{fancyhdr} % Required for customizing headers and footers
\pagestyle{fancy} % Enable custom headers and footers

\renewcommand{\headrulewidth}{0pt} % Top horizontal rule thickness

\fancyhf{} % Clear default headers/footers

\fancyhead[RE]{\small\MakeUppercase{\headertitle}} % Right even page header
\fancyhead[LO]{\small\MakeUppercase{\zgheaderlefttextvalue}}
\fancyhead[LE, RO]{\small\thepage} % Left even and right odd page header


%----------------------------------------------------------------------------------------
% HEADING STYLES
%----------------------------------------------------------------------------------------

\usepackage[nobottomtitles]{titlesec} % Required for modifying sections, passing the option to avoid titles in the bottom of the page

\setcounter{secnumdepth}{0} % Don't number sections at any level

% Heading anchors.
% Create stable PDF destinations for manually referenced headings.
% With secnumdepth set to 0, LaTeX does not create numbered-section reference
% anchors, so Pandoc heading labels may otherwise resolve to Doc-Start.
% The patch inserts a hyperref anchor before each visible heading while keeping
% section numbering disabled and preserving the existing titlesec formatting.
\makeatletter
\pretocmd{\section}{\phantomsection}{}{\ClassWarning{ZGCoreArticle_2026}{Could not patch \string\section\space for PDF heading anchors}}
\pretocmd{\subsection}{\phantomsection}{}{\ClassWarning{ZGCoreArticle_2026}{Could not patch \string\subsection\space for PDF heading anchors}}
\pretocmd{\subsubsection}{\phantomsection}{}{\ClassWarning{ZGCoreArticle_2026}{Could not patch \string\subsubsection\space for PDF heading anchors}}
\makeatother

% Section heading format.
\titleformat
	{\section} % Section type being modified
	[block] % Section layout type, can be: hang, block, display, runin, leftmargin, rightmargin, drop, wrap, frame
	{\raggedright\linespread{1}\fontsize{16pt}{16pt}\selectfont\FiraSans\bfseries} % Text formatting of the whole section, i.e. label and title
	{\thesection} % Section label (e.g. number) and its formatting
	{5pt} % Horizontal space between the section label and title
	{} % Code before the section title
	[\vspace{-0.8\baselineskip}\hspace*{-\leftmarginwidth}\hspace*{-\leftmarginwidth}\textcolor{ZGprimary}{\rule{\paperwidth}{1pt}}] % Code for the rule after the section title

\titlespacing*{\section}{0pt}{\baselineskip}{-3pt} % Spacing around section titles, the order is: left, before and after

% Subsection heading format.
\titleformat
	{\subsection} % Section type being modified
	[block] % Section layout type, can be: hang, block, display, runin, leftmargin, rightmargin, drop, wrap, frame
	{\raggedright\linespread{1}\fontsize{14pt}{14pt}\selectfont\FiraSans\bfseries} % Text formatting of the whole section, i.e. label and title
	{\thesubsection} % Section label (e.g. number) and its formatting
	{5pt} % Horizontal space between the section label and title
	{} % Code before the section title
	[] % Code after the section title

\titlespacing*{\subsection}{0pt}{8pt}{0pt} % Spacing around section titles, the order is: left, before and after

% Subsubsection heading format.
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
% TABLES
%----------------------------------------------------------------------------------------

% Table package dependencies and column helpers.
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
% CAPTIONS
%----------------------------------------------------------------------------------------

\usepackage{caption} % Required for customizing captions

\captionsetup{format=hang,justification=raggedright,singlelinecheck=false} % Caption text to hang to the right of the label, including the cases when the caption fits on a single line
\captionsetup[figure]{name={Fig.}} % Fig. instead of Figure
\captionsetup[table]{name={Tab.}} % Tab. instead of Table
\captionsetup{labelsep=none} % Remove the default separator in favor of the one added in the box
\captionsetup{font=small} % Reduce captions font size

% Boxed caption labels.
\DeclareCaptionLabelFormat{tabbox}{\raisebox{-3pt}{\begin{captionlabelbox}#1\hspace{2pt}#2:\end{captionlabelbox}}\hspace{6pt}} % Define a caption style for tables to put the label in a box
\captionsetup[table]{labelformat=tabbox} % Set the label format for tables to use the box
\DeclareCaptionLabelFormat{figbox}{\raisebox{-4.5pt}{\begin{captionlabelbox}#1\hspace{2pt}#2:\end{captionlabelbox}}\hspace{6pt}} % Define a caption style for figures to put the label in a box
\captionsetup[figure]{labelformat=figbox} % Set the label format for figures to use the box


%----------------------------------------------------------------------------------------
% LISTS
%----------------------------------------------------------------------------------------

\usepackage{enumitem} % Required for list customization

\setlist{itemsep=0pt, topsep=0pt} % Customize spacing around and inside lists


%----------------------------------------------------------------------------------------
% LINKS
%----------------------------------------------------------------------------------------
%
% Temporarily moved this section into the pandoc LaTex template -- YG
% \usepackage{hyperref} % Required for links
%
% \hypersetup{
%	colorlinks=true, % Whether to color the text of links
%	urlcolor=ZGprimary, % Color for \url and \href links
%	linkcolor=ZGprimary, % Color for \nameref links
%	citecolor=ZGprimary, % Color of reference citations
%
%}


%----------------------------------------------------------------------------------------
% ARTICLE METADATA AND TITLE RENDERING
%----------------------------------------------------------------------------------------

% First-page article title block.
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
		\IBMPlexSans % Use IBM Plex Sans
		
		\vspace{0.3em}
		\textbf{\zgjournalname}\\
		\ifdefempty{\articleyear}{\articlevolumeandissue}{\ifdefempty{\articlevolumeandissue}{\articleyear}{\articleyear, \articlevolumeandissue}} % Year/volume-issue fallback chain that avoids dangling separators
		\smallskip % Small vertical break
		
		
		\ifdefempty{\zgjournalissn}{}{ISSN: \zgjournalissn\\} % Print ISSN only when a value is provided
		\ifdefempty{\zgjournaleissn}{}{e-ISSN: \zgjournaleissn\\} % Print online ISSN only when a value is provided
		\ifdefempty{\zgjournalurl}{}{\href{\zgjournalurl}{\nolinkurl{\zgjournalurl}}\\} % Print journal URL only when a value is provided
		\ifdefempty{\zgarticledoilabel}{}{DOI: \href{\zgarticledoiurl}{\nolinkurl{\zgarticledoilabel}}} % DOI compatibility mode: accepts either bare DOI or full DOI URL.
	\endminipage
	
	\vspace{0.85cm} % Vertical whitespace

	\noindent\minipage[t]{0.68\textwidth}
		\raggedright
		{\footnotesize \zglicensetext}
	\endminipage
	\hfill
	\minipage[t]{0.32\textwidth}
		\raggedleft
		\ccbox
	\endminipage

	\vspace{0.55cm} % Vertical whitespace

	\noindent{\FiraSans\fontsize{26pt}{24pt}\selectfont\raggedright\textbf{\articletitle}\par} % Article title
	
	\medskip % Vertical whitespace
	
	\noindent\minipage[t]{0.68\textwidth} % Left column width
		\raggedright % Suppress hyphenation
		\articleauthors % Author(s)
	\endminipage

	\iftoggle{introduction}{%don't draw the abstract box if 'introduction' is on
	}{%display the abstract box otherwise

	\ifdefempty{\articleabstractvalue}{}{%
		\begin{abstractbox}
			\textbf{Abstract:} \articleabstractvalue % Abstract text
		\end{abstractbox}
	}
	
	\noindent\textbf{Keywords:} \keywords % Keywords
	}
}

% Author line rendering in the title block.
\newcommand{\articleauthor}[3]{ % Command to output each author in the title section
	{\fontsize{16pt}{16pt}\selectfont #1}\\ % Author name
	% Render affiliation/email and ORCID without producing an extra blank line
	% when affiliation/email is empty and only ORCID is provided.
	\if\relax\detokenize{#2}\relax
		#3\\
	\else
		#2\if\relax\detokenize{#3}\relax\else\\#3\fi\\
	\fi

	\medskip % Vertical whitespace
}


%----------------------------------------------------------------------------------------
% CUSTOM BOXES
%----------------------------------------------------------------------------------------

\usepackage[most]{tcolorbox} % Required for colored boxes

% Abstract and caption label boxes.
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
% METADATA SETTER COMMANDS
%----------------------------------------------------------------------------------------

\newcommand{\articletitle}[1]{\renewcommand{\articletitle}{#1}}
\newcommand{\headertitle}[1]{\renewcommand{\headertitle}{#1}}
\newcommand{\articlevolume}[1]{\renewcommand{\articlevolume}{#1}}
\newcommand{\articlevolumeandissue}[1]{\renewcommand{\articlevolumeandissue}{#1}}
\newcommand{\articleauthors}[1]{\renewcommand{\articleauthors}{#1}}
\newcommand{\ccbox}[1]{\renewcommand{\ccbox}{#1}}
\newcommand{\orcidlogo}[1]{\renewcommand{\orcidlogo}{#1}}
\newcommand{\zgarticleauthorsheadersvalue}{}
\newcommand{\articleauthorsheaders}[1]{\renewcommand{\zgarticleauthorsheadersvalue}{#1}}
\newcommand{\zgheaderlefttextvalue}{}
\newcommand{\headerlefttext}[1]{\renewcommand{\zgheaderlefttextvalue}{#1}}
\newcommand{\articleyear}[1]{\renewcommand{\articleyear}{#1}}
\newcommand{\DOI}[1]{\renewcommand{\DOI}{#1}}
\newcommand{\keywords}[1]{\renewcommand{\keywords}{#1}}
\newcommand{\articleabstractvalue}{}
\newcommand{\articleabstract}[1]{\renewcommand{\articleabstractvalue}{#1}}