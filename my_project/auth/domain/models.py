from datetime import datetime, date
from my_project import db

artist_song = db.Table(
    'artist_song',
    db.Column('artist_id', db.Integer, db.ForeignKey('artists.artist_id', ondelete='CASCADE'), primary_key=True),
    db.Column('song_id', db.Integer, db.ForeignKey('songs.song_id', ondelete='CASCADE'), primary_key=True)
)


class Country(db.Model):
    __tablename__ = 'countries'
    country_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(100), nullable=False, unique=True)

    users = db.relationship('User', back_populates='country', lazy='select')
    artists = db.relationship('Artist', back_populates='country', lazy='select')
    labels = db.relationship('Label', back_populates='country', lazy='select')

    def put_into_dto(self, include_related=False):
        dto = {
            'country_id': self.country_id,
            'name': self.name
        }
        if include_related:
            dto['users'] = [u.put_into_dto() for u in self.users]
            dto['artists'] = [a.put_into_dto() for a in self.artists]
            dto['labels'] = [l.put_into_dto() for l in self.labels]
        return dto


class Genre(db.Model):
    __tablename__ = 'genres'
    genre_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(50), nullable=False, unique=True)

    songs = db.relationship('Song', back_populates='genre', lazy='select')

    def put_into_dto(self, include_songs=False):
        dto = {
            'genre_id': self.genre_id,
            'name': self.name
        }
        if include_songs:
            dto['songs'] = [s.put_into_dto() for s in self.songs]
        return dto


class SubscriptionType(db.Model):
    __tablename__ = 'subscription_types'
    sub_type_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(50), nullable=False, unique=True)
    price_per_month = db.Column(db.Numeric(5, 2), nullable=False)

    users = db.relationship('User', back_populates='subscription_type', lazy='select')

    def put_into_dto(self, include_users=False):
        dto = {
            'sub_type_id': self.sub_type_id,
            'name': self.name,
            'price_per_month': float(self.price_per_month)
        }
        if include_users:
            dto['users'] = [u.put_into_dto() for u in self.users]
        return dto


class Label(db.Model):
    __tablename__ = 'labels'
    label_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String(100), nullable=False)
    founded_year = db.Column(db.Integer, nullable=True)
    country_id = db.Column(db.Integer, db.ForeignKey('countries.country_id', ondelete='SET NULL'), nullable=True)

    country = db.relationship('Country', back_populates='labels')
    albums = db.relationship('Album', back_populates='label', cascade='all, delete-orphan')

    def put_into_dto(self, include_albums=False):
        dto = {
            'label_id': self.label_id,
            'name': self.name,
            'founded_year': self.founded_year,
            'country_id': self.country_id,
            'country_name': self.country.name if self.country else None
        }
        if include_albums:
            dto['albums'] = [a.put_into_dto() for a in self.albums]
        return dto


class Artist(db.Model):
    __tablename__ = 'artists'
    artist_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    pseudonym = db.Column(db.String(100), nullable=False)
    real_name = db.Column(db.String(100), nullable=True)
    country_id = db.Column(db.Integer, db.ForeignKey('countries.country_id', ondelete='SET NULL'), nullable=True)

    country = db.relationship('Country', back_populates='artists')
    songs = db.relationship('Song', secondary=artist_song, back_populates='artists')

    def put_into_dto(self, include_songs=False):
        dto = {
            'artist_id': self.artist_id,
            'pseudonym': self.pseudonym,
            'real_name': self.real_name,
            'country_id': self.country_id,
            'country_name': self.country.name if self.country else None
        }
        if include_songs:
            dto['songs'] = [s.put_into_dto() for s in self.songs]
        return dto


class User(db.Model):
    __tablename__ = 'users'
    user_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    username = db.Column(db.String(50), nullable=False)
    email = db.Column(db.String(255), nullable=False, unique=True)
    registration_date = db.Column(db.Date, nullable=False, default=date.today)
    country_id = db.Column(db.Integer, db.ForeignKey('countries.country_id', ondelete='SET NULL'), nullable=True)
    sub_type_id = db.Column(db.Integer, db.ForeignKey('subscription_types.sub_type_id', ondelete='SET NULL'), nullable=True)

    country = db.relationship('Country', back_populates='users')
    subscription_type = db.relationship('SubscriptionType', back_populates='users')
    downloads = db.relationship('UserDownload', back_populates='user', cascade='all, delete-orphan')

    def put_into_dto(self, include_downloads=False):
        dto = {
            'user_id': self.user_id,
            'username': self.username,
            'email': self.email,
            'registration_date': self.registration_date.isoformat() if self.registration_date else None,
            'country_id': self.country_id,
            'country_name': self.country.name if self.country else None,
            'sub_type_id': self.sub_type_id,
            'subscription_name': self.subscription_type.name if self.subscription_type else None
        }
        if include_downloads:
            dto['downloaded_songs'] = [d.put_into_dto() for d in self.downloads]
        return dto


class Album(db.Model):
    __tablename__ = 'albums'
    album_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    title = db.Column(db.String(150), nullable=False)
    release_date = db.Column(db.Date, nullable=False)
    label_id = db.Column(db.Integer, db.ForeignKey('labels.label_id', ondelete='CASCADE'), nullable=True)

    label = db.relationship('Label', back_populates='albums')
    songs = db.relationship('Song', back_populates='album', cascade='all, delete-orphan')

    def put_into_dto(self, include_songs=False):
        dto = {
            'album_id': self.album_id,
            'title': self.title,
            'release_date': self.release_date.isoformat() if self.release_date else None,
            'label_id': self.label_id,
            'label_name': self.label.name if self.label else None
        }
        if include_songs:
            dto['songs'] = [s.put_into_dto() for s in self.songs]
        return dto


class Song(db.Model):
    __tablename__ = 'songs'
    song_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    title = db.Column(db.String(150), nullable=False)
    duration_seconds = db.Column(db.Integer, nullable=False)
    price = db.Column(db.Numeric(5, 2), nullable=False)
    downloads_count = db.Column(db.Integer, nullable=True, default=0)
    album_id = db.Column(db.Integer, db.ForeignKey('albums.album_id', ondelete='CASCADE'), nullable=True)
    genre_id = db.Column(db.Integer, db.ForeignKey('genres.genre_id', ondelete='SET NULL'), nullable=True)

    album = db.relationship('Album', back_populates='songs')
    genre = db.relationship('Genre', back_populates='songs')
    artists = db.relationship('Artist', secondary=artist_song, back_populates='songs')
    downloads = db.relationship('UserDownload', back_populates='song', cascade='all, delete-orphan')

    def put_into_dto(self, include_artists=False):
        dto = {
            'song_id': self.song_id,
            'title': self.title,
            'duration_seconds': self.duration_seconds,
            'price': float(self.price),
            'downloads_count': self.downloads_count,
            'album_id': self.album_id,
            'album_title': self.album.title if self.album else None,
            'genre_id': self.genre_id,
            'genre_name': self.genre.name if self.genre else None
        }
        if include_artists:
            dto['artists'] = [a.put_into_dto() for a in self.artists]
        return dto


class UserDownload(db.Model):
    __tablename__ = 'user_downloads'
    download_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.user_id', ondelete='CASCADE'), nullable=False)
    song_id = db.Column(db.Integer, db.ForeignKey('songs.song_id', ondelete='CASCADE'), nullable=False)
    download_date = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    price_paid = db.Column(db.Numeric(5, 2), nullable=False)

    user = db.relationship('User', back_populates='downloads')
    song = db.relationship('Song', back_populates='downloads')

    def put_into_dto(self):
        return {
            'download_id': self.download_id,
            'user_id': self.user_id,
            'username': self.user.username if self.user else None,
            'song_id': self.song_id,
            'song_title': self.song.title if self.song else None,
            'download_date': self.download_date.isoformat() if self.download_date else None,
            'price_paid': float(self.price_paid)
        }
