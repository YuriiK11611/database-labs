from flask import request, jsonify, make_response
from http import HTTPStatus
from my_project.auth.service.services import (
    CountryService, GenreService, SubscriptionTypeService, LabelService,
    ArtistService, UserService, AlbumService, SongService, UserDownloadService
)


class GeneralController:
    service = None

    @classmethod
    def get_all(cls):
        items = cls.service.get_all()
        return make_response(jsonify([item.put_into_dto() for item in items]), HTTPStatus.OK)

    @classmethod
    def get_by_id(cls, record_id: int):
        item = cls.service.get_by_id(record_id)
        if not item:
            return make_response(jsonify({'error': 'Record not found'}), HTTPStatus.NOT_FOUND)
        return make_response(jsonify(item.put_into_dto()), HTTPStatus.OK)

    @classmethod
    def create(cls):
        data = request.get_json()
        item = cls.service.create(data)
        return make_response(jsonify(item.put_into_dto()), HTTPStatus.CREATED)

    @classmethod
    def update(cls, record_id: int):
        data = request.get_json()
        item = cls.service.update(record_id, data)
        if not item:
            return make_response(jsonify({'error': 'Record not found'}), HTTPStatus.NOT_FOUND)
        return make_response(jsonify(item.put_into_dto()), HTTPStatus.OK)

    @classmethod
    def delete(cls, record_id: int):
        deleted = cls.service.delete(record_id)
        if not deleted:
            return make_response(jsonify({'error': 'Record not found'}), HTTPStatus.NOT_FOUND)
        return make_response(jsonify({'message': 'Deleted successfully'}), HTTPStatus.OK)


class CountryController(GeneralController):
    service = CountryService

    @classmethod
    def get_countries_with_details(cls):
        countries = cls.service.get_all()
        return make_response(jsonify([c.put_into_dto(include_related=True) for c in countries]), HTTPStatus.OK)


class GenreController(GeneralController):
    service = GenreService

    @classmethod
    def get_genres_with_songs(cls):
        genres = cls.service.get_all()
        return make_response(jsonify([g.put_into_dto(include_songs=True) for g in genres]), HTTPStatus.OK)


class SubscriptionTypeController(GeneralController):
    service = SubscriptionTypeService

    @classmethod
    def get_subscriptions_with_users(cls):
        subs = cls.service.get_all()
        return make_response(jsonify([s.put_into_dto(include_users=True) for s in subs]), HTTPStatus.OK)


class LabelController(GeneralController):
    service = LabelService

    @classmethod
    def get_labels_with_albums(cls):
        labels = cls.service.get_all()
        return make_response(jsonify([l.put_into_dto(include_albums=True) for l in labels]), HTTPStatus.OK)


class AlbumController(GeneralController):
    service = AlbumService

    @classmethod
    def get_albums_with_songs(cls):
        albums = cls.service.get_all()
        return make_response(jsonify([a.put_into_dto(include_songs=True) for a in albums]), HTTPStatus.OK)


class ArtistController(GeneralController):
    service = ArtistService

    @classmethod
    def get_artists_with_songs(cls):
        artists = cls.service.get_all()
        return make_response(jsonify([a.put_into_dto(include_songs=True) for a in artists]), HTTPStatus.OK)

    @classmethod
    def add_song(cls, artist_id: int, song_id: int):
        artist = cls.service.add_song_to_artist(artist_id, song_id)
        if not artist:
            return make_response(jsonify({'error': 'Artist or Song not found'}), HTTPStatus.NOT_FOUND)
        return make_response(jsonify(artist.put_into_dto(include_songs=True)), HTTPStatus.OK)


class SongController(GeneralController):
    service = SongService

    @classmethod
    def get_songs_with_artists(cls):
        songs = cls.service.get_all()
        return make_response(jsonify([s.put_into_dto(include_artists=True) for s in songs]), HTTPStatus.OK)


class UserController(GeneralController):
    service = UserService

    @classmethod
    def get_users_with_downloads(cls):
        users = cls.service.get_all()
        return make_response(jsonify([u.put_into_dto(include_downloads=True) for u in users]), HTTPStatus.OK)


class UserDownloadController(GeneralController):
    service = UserDownloadService
