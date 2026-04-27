//
//  EditTaskViewController.h
//  todo_app
//
//  Created by Alaa Ayman on 27/04/2026.
//

#import <UIKit/UIKit.h>
#import "Task.h"
NS_ASSUME_NONNULL_BEGIN

@interface EditTaskViewController : UIViewController
@property (nonatomic, strong) Task *task;
@property (nonatomic, copy) void (^onTaskUpdated)(void);
@end

NS_ASSUME_NONNULL_END
