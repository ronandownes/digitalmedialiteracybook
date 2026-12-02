<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:import href="core/pretext-latex.xsl"/>
  <!-- Use the standard Latin Modern family for code. This avoids requiring
       the optional Inconsolata/zi4 font package on a minimal TeX installation. -->
  <xsl:template name="font-xelatex-mono">
    <xsl:if test="$b-needs-mono-font">
      <xsl:text>\setmonofont[BoldFont=lmmonolt10-bold.otf,ItalicFont=lmmonolt10-oblique.otf,BoldItalicFont=lmmonolt10-boldoblique.otf]{lmmonolt10-regular.otf}&#10;</xsl:text>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>
