<div class="welcome-box">

  {% if request.lang == 'nb' %}
  <h1>Velkommen til vokabulartjenesten</h1>
  <p>
    Her publiserer vi åpne vokabularer fra Biblioteksentralen og andre.
    Tjenesten har åpne programmeringsgrensesnitt.
  </p>
  <p>
    OBS: Data er ikke oppdatert siden mai 2025 grunnet bytte av internsystemer i Biblioteksentralen.
    Det er ikke endelig besluttet om tjenesten skal videreføres som den er eller ikke.
  </p>

  {% elseif request.lang == 'nn' %}
  <h1>Velkommen til vokabulartenesten</h1>
  <p>TODO</p>

  {% elseif request.lang == 'en' %}
  <h1>Welcome to the vocabulary service</h1>
  <p>TODO</p>

  {% endif %}
</div>
