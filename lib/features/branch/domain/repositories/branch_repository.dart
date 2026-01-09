import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/branch.dart';

abstract class BranchRepository {
  Future<Either<Failure, List<Branch>>> getBranches();
  Future<Either<Failure, Branch>> getBranch(int id);
  Future<Either<Failure, Branch>> createBranch(Branch branch);
  Future<Either<Failure, Branch>> updateBranch(Branch branch);
  Future<Either<Failure, void>> deleteBranch(int id);
}
