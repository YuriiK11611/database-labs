from flask import Blueprint
from my_project.auth.controller.controllers import (
    CountryController, GenreController, SubscriptionTypeController, LabelController,
    ArtistController, UserController, AlbumController, SongController, UserDownloadController
)

api_bp = Blueprint('api', __name__)

def register_crud_routes(bp, prefix: str, controller):
    bp.add_url_rule(f'/{prefix}', endpoint=f'{prefix}_get_all', view_func=controller.get_all, methods=['GET'])
    bp.add_url_rule(f'/{prefix}/<int:record_id>', endpoint=f'{prefix}_get_by_id', view_func=controller.get_by_id, methods=['GET'])
    bp.add_url_rule(f'/{prefix}', endpoint=f'{prefix}_create', view_func=controller.create, methods=['POST'])
    bp.add_url_rule(f'/{prefix}/<int:record_id>', endpoint=f'{prefix}_update', view_func=controller.update, methods=['PUT'])
    bp.add_url_rule(f'/{prefix}/<int:record_id>', endpoint=f'{prefix}_delete', view_func=controller.delete, methods=['DELETE'])

register_crud_routes(api_bp, 'countries', CountryController)
register_crud_routes(api_bp, 'genres', GenreController)
register_crud_routes(api_bp, 'subscriptions', SubscriptionTypeController)
register_crud_routes(api_bp, 'labels', LabelController)
register_crud_routes(api_bp, 'artists', ArtistController)
register_crud_routes(api_bp, 'users', UserController)
register_crud_routes(api_bp, 'albums', AlbumController)
register_crud_routes(api_bp, 'songs', SongController)
register_crud_routes(api_bp, 'downloads', UserDownloadController)

# M:1 endpoints
api_bp.add_url_rule('/countries/details', view_func=CountryController.get_countries_with_details, methods=['GET'])
api_bp.add_url_rule('/albums/songs', view_func=AlbumController.get_albums_with_songs, methods=['GET'])
api_bp.add_url_rule('/genres/songs', view_func=GenreController.get_genres_with_songs, methods=['GET'])
api_bp.add_url_rule('/labels/albums', view_func=LabelController.get_labels_with_albums, methods=['GET'])
api_bp.add_url_rule('/subscriptions/users', view_func=SubscriptionTypeController.get_subscriptions_with_users, methods=['GET'])

# M:M endpoints
api_bp.add_url_rule('/artists/songs', view_func=ArtistController.get_artists_with_songs, methods=['GET'])
api_bp.add_url_rule('/songs/artists', view_func=SongController.get_songs_with_artists, methods=['GET'])
api_bp.add_url_rule('/artists/<int:artist_id>/songs/<int:song_id>', view_func=ArtistController.add_song, methods=['POST'])
api_bp.add_url_rule('/users/downloads', view_func=UserController.get_users_with_downloads, methods=['GET'])
