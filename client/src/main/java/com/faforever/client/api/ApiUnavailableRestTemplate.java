package com.faforever.client.api;

import com.github.jasminb.jsonapi.JSONAPIDocument;
import com.github.jasminb.jsonapi.Links;
import org.springframework.http.HttpMethod;
import org.springframework.lang.Nullable;
import org.springframework.web.client.RequestCallback;
import org.springframework.web.client.ResponseExtractor;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestTemplate;

import java.net.URI;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

/**
 * Stands in for the REST API when the lobby server has none (AoE Forever runs only the lobby server).
 *
 * <p>Reads answer as if the API had no data: an empty list, an empty JSON:API page, or {@code null}.
 * Writes (uploads, reviews, reports) throw {@link ApiUnavailableException}. Nothing goes over the
 * network, so the player's lobby password is never sent anywhere else.
 */
class ApiUnavailableRestTemplate extends RestTemplate {

  @Override
  public <T> T getForObject(URI url, Class<T> responseType) {
    return emptyValue(responseType);
  }

  @Override
  public <T> T getForObject(String url, Class<T> responseType, Object... uriVariables) {
    return emptyValue(responseType);
  }

  @Override
  public <T> T getForObject(String url, Class<T> responseType, Map<String, ?> uriVariables) {
    return emptyValue(responseType);
  }

  @Override
  protected <T> T doExecute(URI url, @Nullable HttpMethod method, @Nullable RequestCallback requestCallback,
                            @Nullable ResponseExtractor<T> responseExtractor) throws RestClientException {
    throw new ApiUnavailableException();
  }

  @SuppressWarnings("unchecked")
  static <T> T emptyValue(Class<T> type) {
    if (type == null) {
      return null;
    }
    if (type.isAssignableFrom(ArrayList.class)) {
      return (T) new ArrayList<>();
    }
    if (JSONAPIDocument.class.equals(type)) {
      return (T) emptyPage();
    }
    if (String.class.equals(type)) {
      return (T) "";
    }
    return null;
  }

  private static JSONAPIDocument<java.util.List<Object>> emptyPage() {
    HashMap<String, Integer> page = new HashMap<>();
    page.put("number", 1);
    page.put("limit", 0);
    page.put("totalPages", 0);
    page.put("totalRecords", 0);
    HashMap<String, Object> meta = new HashMap<>();
    meta.put("page", page);
    // Not new JSONAPIDocument<>(list): a list is an Iterable, which picks the errors constructor.
    return new JSONAPIDocument<>(new ArrayList<>(), (Links) null, meta);
  }

  public static class ApiUnavailableException extends RestClientException {
    public ApiUnavailableException() {
      super("This needs the website API, which the AoE Forever server does not have yet.");
    }
  }
}
