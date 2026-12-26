<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="tei">

  <xsl:output method="html" encoding="UTF-8" indent="yes" doctype-system="about:legacy-compat"/>

  <xsl:template match="/">
    <html lang="fr">
      <head>
        <meta charset="UTF-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
        <title><xsl:value-of select="/tei:TEI/tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title"/></title>
        <link rel="stylesheet" href="style.css"/>
      </head>
      <body>
        <header>
          <h1><xsl:value-of select="/tei:TEI/tei:teiHeader/tei:fileDesc/tei:titleStmt/tei:title"/></h1>
          <p class="source">
            <strong>Source :</strong>
            <xsl:value-of select="/tei:TEI/tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:msDesc/tei:msIdentifier/tei:repository"/>
            (<xsl:value-of select="/tei:TEI/tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:msDesc/tei:msIdentifier/tei:settlement"/>),
            cote <xsl:value-of select="/tei:TEI/tei:teiHeader/tei:fileDesc/tei:sourceDesc/tei:msDesc/tei:msIdentifier/tei:idno"/>.
          </p>
          <p class="stats">
            <strong>Entrées :</strong> <xsl:value-of select="count(//tei:row[@role='data'])"/>
            (dont <xsl:value-of select="count(//tei:row[@role='data' and @rend='raturee'])"/> raturées)
            | <strong>Occurrences de folios :</strong> <xsl:value-of select="count(//tei:row[@role='data']//tei:ref)"/>
            (actives : <xsl:value-of select="count(//tei:row[@role='data' and not(@rend='raturee')]//tei:ref)"/>)
          </p>
          <div class="controls">
            <button type="button" data-mode="compare" class="active">Vue comparative</button>
            <button type="button" data-mode="diplomatique">Diplomatique seule</button>
            <button type="button" data-mode="courante">Courante seule</button>
            <label class="toggle">
              <input type="checkbox" id="toggle-ratures" checked="checked"/> Afficher les lignes raturées
            </label>
          </div>
        </header>

        <main data-view="compare">
          <div class="grid-edition">
            <section class="panel" id="panel-diplomatique">
              <h2>Édition diplomatique</h2>
              <table>
                <thead>
                  <tr>
                    <th>N°</th>
                    <th>Ville</th>
                    <th>Correspondant</th>
                    <th>Folios</th>
                  </tr>
                </thead>
                <tbody>
                  <xsl:for-each select="//tei:row[@role='data']">
                    <tr>
                      <xsl:attribute name="class">
                        <xsl:choose>
                          <xsl:when test="@rend='raturee'">entry raturee</xsl:when>
                          <xsl:otherwise>entry active</xsl:otherwise>
                        </xsl:choose>
                      </xsl:attribute>
                      <td class="num"><xsl:value-of select="@n"/></td>
                      <td><xsl:apply-templates select="tei:cell[@role='ville']" mode="diplo"/></td>
                      <td><xsl:apply-templates select="tei:cell[@role='correspondant']" mode="diplo"/></td>
                      <td class="folios"><xsl:apply-templates select="tei:cell[@role='folios']" mode="diplo"/></td>
                    </tr>
                  </xsl:for-each>
                </tbody>
              </table>
            </section>

            <section class="panel" id="panel-courante">
              <h2>Édition courante</h2>
              <table>
                <thead>
                  <tr>
                    <th>N°</th>
                    <th>Ville</th>
                    <th>Correspondant</th>
                    <th>Folios</th>
                    <th>Nb</th>
                  </tr>
                </thead>
                <tbody>
                  <xsl:for-each select="//tei:row[@role='data']">
                    <tr>
                      <xsl:attribute name="class">
                        <xsl:choose>
                          <xsl:when test="@rend='raturee'">entry raturee</xsl:when>
                          <xsl:otherwise>entry active</xsl:otherwise>
                        </xsl:choose>
                      </xsl:attribute>
                      <td class="num"><xsl:value-of select="@n"/></td>
                      <td><xsl:apply-templates select="tei:cell[@role='ville']" mode="courante"/></td>
                      <td><xsl:apply-templates select="tei:cell[@role='correspondant']" mode="courante"/></td>
                      <td class="folios"><xsl:apply-templates select="tei:cell[@role='folios']" mode="courante"/></td>
                      <td class="count"><xsl:value-of select="count(tei:cell[@role='folios']//tei:ref)"/></td>
                    </tr>
                  </xsl:for-each>
                </tbody>
              </table>
            </section>
          </div>

          <section class="panel notes-section">
            <h2>Apparat critique et corrections par rapport à l’IA</h2>
            <ul class="notes-list">
              <xsl:for-each select="//tei:row[@role='data'][.//tei:note[@type='critique']]">
                <li>
                  <strong>Ligne <xsl:value-of select="@n"/> :</strong>
                  <xsl:for-each select=".//tei:note[@type='critique']">
                    <span class="note-item"><xsl:value-of select="."/></span>
                    <xsl:if test="position() != last()"> — </xsl:if>
                  </xsl:for-each>
                </li>
              </xsl:for-each>
            </ul>
          </section>

          <section class="panel index-section">
            <h2>Index des lieux géolocalisés (référentiel &lt;standOff&gt;)</h2>
            <table>
              <thead>
                <tr>
                  <th>Lieu normalisé</th>
                  <th>Forme historique</th>
                  <th>Pays</th>
                  <th>Coordonnées (lat lon)</th>
                  <th>Remarque</th>
                </tr>
              </thead>
              <tbody>
                <xsl:for-each select="//tei:standOff/tei:listPlace/tei:place">
                  <tr>
                    <td><xsl:value-of select="tei:placeName[not(@type)]"/></td>
                    <td><xsl:value-of select="tei:placeName[@type='historique']"/></td>
                    <td><xsl:value-of select="tei:country"/></td>
                    <td class="mono"><xsl:value-of select="tei:location/tei:geo"/></td>
                    <td><xsl:value-of select="tei:note"/></td>
                  </tr>
                </xsl:for-each>
              </tbody>
            </table>
          </section>
        </main>

        <script src="app.js"></script>
      </body>
    </html>
  </xsl:template>

  <xsl:template match="tei:note" mode="diplo"/>
  <xsl:template match="tei:choice" mode="diplo">
    <xsl:apply-templates select="tei:orig | tei:abbr" mode="diplo"/>
  </xsl:template>
  <xsl:template match="tei:hi[@rend='sup']" mode="diplo">
    <sup><xsl:apply-templates mode="diplo"/></sup>
  </xsl:template>
  <xsl:template match="tei:del" mode="diplo">
    <del class="{@rend}"><xsl:apply-templates mode="diplo"/></del>
  </xsl:template>
  <xsl:template match="tei:unclear" mode="diplo">
    <span class="unclear" title="Lecture incertaine ({@reason})">[<xsl:apply-templates mode="diplo"/>?]</span>
  </xsl:template>
  <xsl:template match="tei:ref" mode="diplo">
    <span class="folio-ref"><xsl:apply-templates mode="diplo"/></span>
  </xsl:template>

  <xsl:template match="tei:note" mode="courante"/>
  <xsl:template match="tei:choice" mode="courante">
    <xsl:apply-templates select="tei:reg | tei:expan" mode="courante"/>
  </xsl:template>
  <xsl:template match="tei:hi[@rend='sup']" mode="courante">
    <xsl:apply-templates mode="courante"/>
  </xsl:template>
  <xsl:template match="tei:del" mode="courante">
    <del class="courante-del"><xsl:apply-templates mode="courante"/></del>
  </xsl:template>
  <xsl:template match="tei:unclear" mode="courante">
    <span class="unclear" title="Lecture incertaine ({@reason})"><xsl:apply-templates mode="courante"/></span>
  </xsl:template>
  <xsl:template match="tei:ref" mode="courante">
    <span class="folio-ref"><xsl:apply-templates mode="courante"/></span>
  </xsl:template>
</xsl:stylesheet>
