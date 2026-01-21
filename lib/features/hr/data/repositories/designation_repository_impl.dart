import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/designation.dart';
import '../../domain/repositories/designation_repository.dart';
import '../datasources/designation_remote_data_source.dart';

class DesignationRepositoryImpl implements DesignationRepository {
  final DesignationRemoteDataSource remoteDataSource;

  DesignationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Designation>>> getDesignations() async {
    try {
      final remoteData = await remoteDataSource.getDesignations();
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Designation>> createDesignation(
    Designation designation,
  ) async {
    try {
      final remoteData = await remoteDataSource.createDesignation(designation);
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Designation>> updateDesignation(
    Designation designation,
  ) async {
    try {
      final remoteData = await remoteDataSource.updateDesignation(designation);
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDesignation(int id) async {
    try {
      await remoteDataSource.deleteDesignation(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
