%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Zhovten Games Game Studio Article
% Class Wrapper
% Version 1.0 (March 20, 2026)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{ZGJournalArticle_2026}[2026/03/20 Zhovten Games Game Studio Article Class v1.0]

% Inheritance: reuse the proven game studio core class as the base layer.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{ZGCoreArticle_2026}}
\ProcessOptions\relax
\LoadClass{ZGCoreArticle_2026}

% Composition: keep branding and metadata mapping in a dedicated package.
\RequirePackage{ZGBrandLayer}
