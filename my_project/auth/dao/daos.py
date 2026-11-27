from datetime import date, datetime
from my_project import db
from my_project.auth.domain.models import (
    Country, Genre, SubscriptionType, Label,
    Artist, User, Album, Song, UserDownload
)


class GeneralDAO:
    model = None

    @classmethod
    def find_all(cls):
        return cls.model.query.all()

    @classmethod
    def find_by_id(cls, record_id: int):
        return db.session.get(cls.model, record_id)

    @classmethod
    def create(cls, data: dict):
        cleaned_data = cls._prepare_dates(data.copy())
        instance = cls.model(**cleaned_data)
        db.session.add(instance)
        db.session.commit()
        return instance

    @classmethod
    def update(cls, record_id: int, data: dict):
        instance = db.session.get(cls.model, record_id)
        if not instance:
            return None
        cleaned_data = cls._prepare_dates(data.copy())
        for key, value in cleaned_data.items():
            if hasattr(instance, key):
                setattr(instance, key, value)
        db.session.commit()
        return instance

    @classmethod
    def delete(cls, record_id: int):
        instance = db.session.get(cls.model, record_id)
        if not instance:
            return False
        db.session.delete(instance)
        db.session.commit()
        return True

    @staticmethod
    def _prepare_dates(data: dict):
        for field in ('registration_date', 'release_date'):
            if field in data and isinstance(data[field], str):
                data[field] = date.fromisoformat(data[field])
        if 'download_date' in data and isinstance(data['download_date'], str):
            data['download_date'] = datetime.fromisoformat(data['download_date'])
        return data


class CountryDAO(GeneralDAO):
    model = Country

class GenreDAO(GeneralDAO):
    model = Genre

class SubscriptionTypeDAO(GeneralDAO):
    model = SubscriptionType

class LabelDAO(GeneralDAO):
    model = Label

class ArtistDAO(GeneralDAO):
    model = Artist

    @staticmethod
    def link_song(artist_id: int, song_id: int):
        artist = db.session.get(Artist, artist_id)
        song = db.session.get(Song, song_id)
        if not artist or not song:
            return None
        if song not in artist.songs:
            artist.songs.append(song)
            db.session.commit()
        return artist

    @staticmethod
    def unlink_song(artist_id: int, song_id: int):
        artist = db.session.get(Artist, artist_id)
        song = db.session.get(Song, song_id)
        if not artist or not song:
            return None
        if song in artist.songs:
            artist.songs.remove(song)
            db.session.commit()
        return artist

class UserDAO(GeneralDAO):
    model = User

class AlbumDAO(GeneralDAO):
    model = Album

class SongDAO(GeneralDAO):
    model = Song

class UserDownloadDAO(GeneralDAO):
    model = UserDownload
