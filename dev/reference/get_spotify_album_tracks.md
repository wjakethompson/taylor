# Spotify album information

Access the Spotify API to get a track listing for an album.

## Usage

``` r
get_spotify_album_tracks(album_id, api_key = get_spotify_access_token())
```

## Arguments

- album_id:

  The Spotify ID for an album.

- api_key:

  A Spotify access token, from
  [`get_spotify_access_token()`](https://taylor.wjakethompson.com/dev/reference/spotify-api.md).

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
with containing the track listing with 1 row per track:

- `track_name`: The name of the track.

- `track_uri`: The Spotify track ID.

## See also

Other API access:
[`get_reccobeats_audio_features()`](https://taylor.wjakethompson.com/dev/reference/get_reccobeats_audio_features.md),
[`get_soundstat_audio_features()`](https://taylor.wjakethompson.com/dev/reference/get_soundstat_audio_features.md),
[`get_spotify_track_info()`](https://taylor.wjakethompson.com/dev/reference/get_spotify_track_info.md)

## Examples

``` r
# 1989 (Taylor's Version)
get_spotify_album_tracks(album_id = "1o59UpKw81iHR0HPiSkJR0")
#> Error in httr2::req_perform(httr2::req_retry(httr2::req_auth_bearer_token(httr2::req_url_path_append(httr2::req_url_path_append(httr2::req_url_path_append(httr2::request("https://api.spotify.com/v1"),     "albums"), album_id), "tracks?limit=50"), spotify_token$access_token),     max_tries = 10)): HTTP 403 Forbidden.
```
