from my_project.auth.dao.daos import (
    CountryDAO, GenreDAO, SubscriptionTypeDAO, LabelDAO,
    ArtistDAO, UserDAO, AlbumDAO, SongDAO, UserDownloadDAO
)


class GeneralService:
    dao = None

    @classmethod
    def get_all(cls):
        return cls.dao.find_all()

    @classmethod
    def get_by_id(cls, record_id: int):
        return cls.dao.find_by_id(record_id)

    @classmethod
    def create(cls, data: dict):
        return cls.dao.create(data)

    @classmethod
    def update(cls, record_id: int, data: dict):
        return cls.dao.update(record_id, data)

    @classmethod
    def delete(cls, record_id: int):
        return cls.dao.delete(record_id)


class CountryService(GeneralService):
    dao = CountryDAO

class GenreService(GeneralService):
    dao = GenreDAO

class SubscriptionTypeService(GeneralService):
    dao = SubscriptionTypeDAO

class LabelService(GeneralService):
    dao = LabelDAO

class ArtistService(GeneralService):
    dao = ArtistDAO

    @staticmethod
    def add_song_to_artist(artist_id: int, song_id: int):
        return ArtistDAO.link_song(artist_id, song_id)

    @staticmethod
    def remove_song_from_artist(artist_id: int, song_id: int):
        return ArtistDAO.unlink_song(artist_id, song_id)

class UserService(GeneralService):
    dao = UserDAO

class AlbumService(GeneralService):
    dao = AlbumDAO

class SongService(GeneralService):
    dao = SongDAO

class UserDownloadService(GeneralService):
    dao = UserDownloadDAO
