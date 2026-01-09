import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/branch.dart';
import '../repositories/branch_repository.dart';

class GetBranches {
  final BranchRepository repository;

  GetBranches(this.repository);

  Future<Either<Failure, List<Branch>>> call() async {
    return await repository.getBranches();
  }
}

class GetBranch {
  final BranchRepository repository;

  GetBranch(this.repository);

  Future<Either<Failure, Branch>> call(int id) async {
    return await repository.getBranch(id);
  }
}

class CreateBranch {
  final BranchRepository repository;

  CreateBranch(this.repository);

  Future<Either<Failure, Branch>> call(Branch branch) async {
    return await repository.createBranch(branch);
  }
}

class UpdateBranch {
  final BranchRepository repository;

  UpdateBranch(this.repository);

  Future<Either<Failure, Branch>> call(Branch branch) async {
    return await repository.updateBranch(branch);
  }
}

class DeleteBranch {
  final BranchRepository repository;

  DeleteBranch(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteBranch(id);
  }
}
